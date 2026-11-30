<?php
declare(strict_types=1);

date_default_timezone_set('UTC');

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Access-Control-Allow-Methods: GET, POST, PATCH, OPTIONS');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

final class ApiError extends RuntimeException
{
    public function __construct(
        public readonly int $status,
        string $message
    ) {
        parent::__construct($message);
    }
}

function respond(array $data, int $status = 200): never
{
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_SLASHES | JSON_INVALID_UTF8_SUBSTITUTE);
    exit;
}

function database(): PDO
{
    static $pdo;

    if ($pdo instanceof PDO) {
        return $pdo;
    }

    $host = getenv('HWT_DB_HOST') ?: '127.0.0.1';
    $port = getenv('HWT_DB_PORT') ?: '3306';
    $name = getenv('HWT_DB_NAME') ?: 'health_wellness_tracker_db';
    $user = getenv('HWT_DB_USER') ?: 'root';
    $password = getenv('HWT_DB_PASSWORD') ?: '';

    $pdo = new PDO(
        "mysql:host={$host};port={$port};dbname={$name};charset=utf8mb4",
        $user,
        $password,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]
    );

    return $pdo;
}

function request_body(): array
{
    $body = json_decode(file_get_contents('php://input'), true);
    if (!is_array($body)) {
        throw new ApiError(400, 'Request body must be valid JSON.');
    }

    return $body;
}

function token_part(string $value): string
{
    return rtrim(strtr(base64_encode($value), '+/', '-_'), '=');
}

function issue_token(array $user): string
{
    $payload = token_part(json_encode([
        'sub' => (int) $user['user_id'],
        'exp' => time() + 60 * 60 * 24 * 7,
        'nonce' => bin2hex(random_bytes(16)),
    ], JSON_THROW_ON_ERROR));
    $signature = token_part(hash_hmac('sha256', $payload, $user['password_hash'], true));

    return $payload . '.' . $signature;
}

function authorization_header(): string
{
    $headers = function_exists('getallheaders') ? getallheaders() : [];
    foreach ($headers as $name => $value) {
        if (strtolower((string) $name) === 'authorization') {
            return (string) $value;
        }
    }

    return (string) ($_SERVER['HTTP_AUTHORIZATION'] ?? '');
}

function authenticated_user(PDO $pdo): array
{
    $header = authorization_header();
    if (!preg_match('/^Bearer ([A-Za-z0-9_.-]+)$/', $header, $matches)) {
        throw new ApiError(401, 'Please sign in to continue.');
    }

    $parts = explode('.', $matches[1]);
    if (count($parts) !== 2) {
        throw new ApiError(401, 'Your session is invalid. Please sign in again.');
    }

    $json = base64_decode(strtr($parts[0], '-_', '+/'), true);
    $claims = $json === false ? null : json_decode($json, true);
    $userId = is_array($claims) ? filter_var($claims['sub'] ?? null, FILTER_VALIDATE_INT) : false;
    if (!$userId || (int) ($claims['exp'] ?? 0) < time()) {
        throw new ApiError(401, 'Your session has expired. Please sign in again.');
    }

    $statement = $pdo->prepare(
        'SELECT user_id, username, password_hash, full_name, email, phone, role, active
         FROM users WHERE user_id = :id AND active = 1 LIMIT 1'
    );
    $statement->execute(['id' => $userId]);
    $user = $statement->fetch();
    if (!$user) {
        throw new ApiError(401, 'Your account is unavailable. Please sign in again.');
    }

    $expected = token_part(hash_hmac('sha256', $parts[0], $user['password_hash'], true));
    if (!hash_equals($expected, $parts[1])) {
        throw new ApiError(401, 'Your session is invalid. Please sign in again.');
    }

    return $user;
}

function public_user(array $user, ?array $student = null, string $access = 'student'): array
{
    return [
        'id' => (int) $user['user_id'],
        'username' => $user['username'],
        'full_name' => $user['full_name'],
        'email' => $user['email'],
        'phone' => $user['phone'],
        'role' => $user['role'],
        'access' => $access,
        'student' => $student,
    ];
}

function optional_student_for_user(PDO $pdo, int $userId): ?array
{
    $statement = $pdo->prepare(
        'SELECT student_id, admission_no, gender, date_of_birth, school_level, programme, consent_share
         FROM students WHERE user_id = :user_id AND active = 1 LIMIT 1'
    );
    $statement->execute(['user_id' => $userId]);
    $student = $statement->fetch();
    if (!$student) {
        return null;
    }

    $student['student_id'] = (int) $student['student_id'];
    $student['consent_share'] = (bool) $student['consent_share'];
    return $student;
}

function student_for_user(PDO $pdo, int $userId): array
{
    $student = optional_student_for_user($pdo, $userId);
    if (!$student) {
        throw new ApiError(403, 'This account does not have an active student profile.');
    }

    return $student;
}

function user_access(PDO $pdo, array $user, ?array $student): string
{
    if ($user['role'] === 'Administrator') {
        return 'staff';
    }
    if ($student !== null) {
        return 'student';
    }

    $statement = $pdo->prepare('SELECT 1 FROM counsellors WHERE user_id = :user_id AND active = 1 LIMIT 1');
    $statement->execute(['user_id' => $user['user_id']]);
    return $statement->fetchColumn() ? 'staff' : 'unlinked';
}

function audit(PDO $pdo, ?int $userId, string $action, string $table, ?string $recordId, string $description): void
{
    $statement = $pdo->prepare(
        'INSERT INTO audit_log (user_id, action, table_name, record_id, description, ip_address)
         VALUES (:user_id, :action, :table_name, :record_id, :description, :ip_address)'
    );
    $statement->execute([
        'user_id' => $userId,
        'action' => $action,
        'table_name' => $table,
        'record_id' => $recordId,
        'description' => $description,
        'ip_address' => $_SERVER['REMOTE_ADDR'] ?? null,
    ]);
}

function cast_indicator(array $indicator): array
{
    $indicator['indicator_id'] = (int) $indicator['indicator_id'];
    $indicator['target'] = $indicator['target'] === null ? null : (float) $indicator['target'];
    return $indicator;
}

function cast_entry(array $entry): array
{
    $entry['indicator_value_id'] = (int) $entry['indicator_value_id'];
    $entry['indicator_id'] = (int) $entry['indicator_id'];
    $entry['value'] = (float) $entry['value'];
    $entry['target'] = $entry['target'] === null ? null : (float) $entry['target'];
    $entry['variance_from_target'] = $entry['variance_from_target'] === null
        ? null
        : (float) $entry['variance_from_target'];
    return $entry;
}

function month_rows(PDO $pdo, int $studentId, string $month): array
{
    $statement = $pdo->prepare(
        'SELECT i.domain, i.indicator_name, i.unit, i.target, iv.value, iv.period_label
         FROM indicator_values iv
         INNER JOIN indicators i ON i.indicator_id = iv.indicator_id
         WHERE iv.student_id = :student_id
           AND iv.period_label >= :month_start
           AND iv.period_label < :next_month'
    );
    $statement->execute([
        'student_id' => $studentId,
        'month_start' => $month . '-01',
        'next_month' => (new DateTimeImmutable($month . '-01'))->modify('+1 month')->format('Y-m-d'),
    ]);

    return $statement->fetchAll();
}

function save_summary(
    PDO $pdo,
    string $table,
    string $idColumn,
    int $studentId,
    ?int $termId,
    string $period,
    array $values
): void {
    $find = $pdo->prepare(
        "SELECT {$idColumn} FROM {$table}
         WHERE student_id = :student_id AND period_label = :period_label
           AND term_id <=> :term_id LIMIT 1 FOR UPDATE"
    );
    $find->execute([
        'student_id' => $studentId,
        'period_label' => $period,
        'term_id' => $termId,
    ]);
    $id = $find->fetchColumn();

    if ($id !== false) {
        $assignments = [];
        $parameters = ['id' => $id];
        foreach ($values as $column => $value) {
            $assignments[] = "{$column} = :{$column}";
            $parameters[$column] = $value;
        }
        $update = $pdo->prepare(
            "UPDATE {$table} SET " . implode(', ', $assignments) . " WHERE {$idColumn} = :id"
        );
        $update->execute($parameters);
        return;
    }

    $columns = ['student_id', 'term_id', 'period_label', ...array_keys($values)];
    $parameters = [
        'student_id' => $studentId,
        'term_id' => $termId,
        'period_label' => $period,
        ...$values,
    ];
    $placeholders = array_map(static fn (string $column): string => ':' . $column, $columns);
    $insert = $pdo->prepare(
        "INSERT INTO {$table} (" . implode(', ', $columns) . ') VALUES (' . implode(', ', $placeholders) . ')'
    );
    $insert->execute($parameters);
}

function refresh_summaries(PDO $pdo, int $studentId, ?int $termId, string $month): void
{
    $rows = month_rows($pdo, $studentId, $month);
    $groups = [];
    foreach ($rows as $row) {
        $domain = $row['domain'];
        $groups[$domain][] = $row;
    }

    if (!empty($groups['Mood'])) {
        $values = array_map(static fn (array $row): float => (float) $row['value'], $groups['Mood']);
        $average = array_sum($values) / count($values);
        $mood = match (true) {
            $average < 2 => 'Very low',
            $average < 4 => 'Low',
            $average < 6 => 'Steady',
            $average < 8 => 'Good',
            default => 'Very good',
        };
        save_summary($pdo, 'mood_summary', 'mood_summary_id', $studentId, $termId, $month, [
            'entries_count' => count($values),
            'average_score' => round($average, 2),
            'dominant_mood' => $mood,
            'low_mood_days' => count(array_filter($values, static fn (float $value): bool => $value <= 3)),
            'trend' => null,
        ]);
    }

    if (!empty($groups['Fitness'])) {
        $steps = 0;
        $minutes = 0;
        $workoutDays = [];
        foreach ($groups['Fitness'] as $row) {
            $name = strtolower($row['indicator_name']);
            $unit = strtolower((string) $row['unit']);
            if (str_contains($name, 'step') || str_contains($unit, 'step')) {
                $steps += (int) $row['value'];
            } elseif (str_contains($name, 'minute') || str_contains($unit, 'minute')) {
                $minutes += (int) $row['value'];
            }
            $workoutDays[$row['period_label']] = true;
        }
        save_summary($pdo, 'fitness_summary', 'fitness_summary_id', $studentId, $termId, $month, [
            'steps' => $steps,
            'active_minutes' => $minutes,
            'calories' => null,
            'workouts' => count($workoutDays),
            'average_daily_steps' => round($steps / max(1, count($workoutDays)), 2),
        ]);
    }

    if (!empty($groups['Sleep'])) {
        $sleep = array_map(static fn (array $row): float => (float) $row['value'], $groups['Sleep']);
        $target = (float) ($groups['Sleep'][0]['target'] ?? 8);
        save_summary($pdo, 'sleep_summary', 'sleep_summary_id', $studentId, $termId, $month, [
            'average_sleep_hours' => round(array_sum($sleep) / count($sleep), 2),
            'bedtime' => null,
            'nights_below_target' => count(array_filter($sleep, static fn (float $value): bool => $value < $target)),
            'sleep_quality' => null,
        ]);
    }

    if (!empty($groups['Nutrition'])) {
        $nutrition = array_values(array_filter(
            $groups['Nutrition'],
            static fn (array $row): bool => str_contains(strtolower($row['indicator_name']), 'water')
                || str_contains(strtolower((string) $row['unit']), 'glass')
        ));
        if ($nutrition !== []) {
            $water = array_map(static fn (array $row): float => (float) $row['value'], $nutrition);
            save_summary($pdo, 'nutrition_summary', 'nutrition_summary_id', $studentId, $termId, $month, [
                'meals_logged' => 0,
                'daily_water_glasses' => round(array_sum($water) / count($water), 2),
                'skipped_meals' => 0,
                'junk_food_days' => 0,
            ]);
        }
    }

    if (!empty($groups['Stress'])) {
        $stress = array_map(static fn (array $row): float => (float) $row['value'], $groups['Stress']);
        $average = array_sum($stress) / count($stress);
        $risk = match (true) {
            $average >= 8 => 'High',
            $average >= 6 => 'Moderate',
            $average >= 4 => 'Low',
            default => 'None',
        };
        save_summary($pdo, 'stress_summary', 'stress_summary_id', $studentId, $termId, $month, [
            'average_stress' => round($average, 2),
            'high_stress_days' => count(array_filter($stress, static fn (float $value): bool => $value >= 8)),
            'coping_sessions' => 0,
            'self_assessment_score' => null,
            'risk_flag' => $risk,
        ]);
    }
}

function create_alert_if_needed(
    PDO $pdo,
    int $studentId,
    int $indicatorId,
    ?int $termId,
    string $period,
    array $indicator,
    float $value
): ?int {
    $domain = $indicator['domain'];
    $target = $indicator['target'] === null ? null : (float) $indicator['target'];
    $unit = (string) ($indicator['unit'] ?? '');
    $threshold = $target ?? 0;
    $condition = 'Below';
    $severity = null;
    $risk = match ($domain) {
        'Mood' => $value <= 2 ? 'Critical' : ($target !== null && $value < $target * 0.5 ? 'Warning' : null),
        'Stress' => $value >= 8 ? 'Critical' : ($target !== null && $value > max($target * 1.5, 6) ? 'Warning' : null),
        'Sleep' => $value <= 3 ? 'Critical' : ($target !== null && $value < $target * 0.5 ? 'Warning' : null),
        'Fitness' => $target !== null && $value < $target * 0.25 ? 'Warning' : null,
        'Nutrition' => $target !== null && $value < $target * 0.5 ? 'Warning' : null,
        default => null,
    };

    if ($risk === null) {
        return null;
    }
    if ($domain === 'Stress') {
        $condition = 'Above';
    }

    $lockName = 'hwt-alert-' . substr(hash('sha256', "{$studentId}:{$indicatorId}:{$period}"), 0, 54);
    $lock = $pdo->prepare('SELECT GET_LOCK(:lock_name, 5)');
    $lock->execute(['lock_name' => $lockName]);
    if ((int) $lock->fetchColumn() !== 1) {
        throw new RuntimeException('Could not safely lock the alert period.');
    }

    try {
        $existing = $pdo->prepare(
            'SELECT alert_id FROM alerts
             WHERE student_id = :student_id AND indicator_id = :indicator_id
               AND term_id <=> :term_id AND period_label = :period_label LIMIT 1'
        );
        $existing->execute([
            'student_id' => $studentId,
            'indicator_id' => $indicatorId,
            'term_id' => $termId,
            'period_label' => $period,
        ]);
        $existingId = $existing->fetchColumn();
        if ($existingId !== false) {
            return (int) $existingId;
        }

        $insert = $pdo->prepare(
            'INSERT INTO alerts
                (student_id, indicator_id, term_id, period_label, threshold, condition_type, severity, message)
             VALUES
                (:student_id, :indicator_id, :term_id, :period_label, :threshold, :condition_type, :severity, :message)'
        );
        $insert->execute([
            'student_id' => $studentId,
            'indicator_id' => $indicatorId,
            'term_id' => $termId,
            'period_label' => $period,
            'threshold' => $threshold,
            'condition_type' => $condition,
            'severity' => $risk,
            'message' => "{$indicator['indicator_name']} is outside your wellness target ({$value} {$unit}). Consider checking in with your support network.",
        ]);

        return (int) $pdo->lastInsertId();
    } finally {
        $release = $pdo->prepare('SELECT RELEASE_LOCK(:lock_name)');
        $release->execute(['lock_name' => $lockName]);
    }
}

try {
    $pdo = database();
    $action = (string) ($_GET['action'] ?? 'health');
    $method = $_SERVER['REQUEST_METHOD'];

    if ($action === 'health' && $method === 'GET') {
        $pdo->query('SELECT 1');
        respond(['ok' => true, 'service' => 'Health and Wellness Tracker API', 'database' => 'connected']);
    }

    if ($action === 'register' && $method === 'POST') {
        $body = request_body();
        $username = trim((string) ($body['username'] ?? ''));
        $fullName = trim((string) ($body['full_name'] ?? ''));
        $email = strtolower(trim((string) ($body['email'] ?? '')));
        $password = (string) ($body['password'] ?? '');
        $gender = trim((string) ($body['gender'] ?? 'Other'));
        $schoolLevel = trim((string) ($body['school_level'] ?? 'Tertiary'));

        if (!preg_match('/^[A-Za-z0-9_.-]{3,50}$/', $username)) {
            throw new ApiError(422, 'Choose a username with 3–50 letters, numbers, dots, dashes, or underscores.');
        }
        if ($fullName === '' || mb_strlen($fullName) > 150) {
            throw new ApiError(422, 'Enter your full name.');
        }
        if (!filter_var($email, FILTER_VALIDATE_EMAIL) || mb_strlen($email) > 150) {
            throw new ApiError(422, 'Enter a valid email address.');
        }
        if (strlen($password) < 8) {
            throw new ApiError(422, 'Use a password with at least 8 characters.');
        }
        if (!in_array($gender, ['Male', 'Female', 'Other'], true)) {
            throw new ApiError(422, 'Choose a valid gender option.');
        }
        if (!in_array($schoolLevel, ['Secondary', 'Tertiary', 'College', 'University'], true)) {
            throw new ApiError(422, 'Choose a valid education level.');
        }

        $pdo->beginTransaction();
        $insertUser = $pdo->prepare(
            "INSERT INTO users (username, password_hash, full_name, email, role, active)
             VALUES (:username, :password_hash, :full_name, :email, 'User', 1)"
        );
        $insertUser->execute([
            'username' => $username,
            'password_hash' => password_hash($password, PASSWORD_DEFAULT),
            'full_name' => $fullName,
            'email' => $email,
        ]);
        $userId = (int) $pdo->lastInsertId();

        $insertStudent = $pdo->prepare(
            'INSERT INTO students (user_id, admission_no, gender, school_level, consent_share, active)
             VALUES (:user_id, :admission_no, :gender, :school_level, 0, 1)'
        );
        $insertStudent->execute([
            'user_id' => $userId,
            'admission_no' => 'HWT-' . strtoupper(bin2hex(random_bytes(5))),
            'gender' => $gender,
            'school_level' => $schoolLevel,
        ]);
        $student = student_for_user($pdo, $userId);
        audit($pdo, $userId, 'REGISTER', 'users', (string) $userId, 'Student account created.');
        $pdo->commit();

        $userQuery = $pdo->prepare(
            'SELECT user_id, username, password_hash, full_name, email, phone, role, active
             FROM users WHERE user_id = :user_id LIMIT 1'
        );
        $userQuery->execute(['user_id' => $userId]);
        $user = $userQuery->fetch();
        respond(['ok' => true, 'token' => issue_token($user), 'user' => public_user($user, $student, 'student')], 201);
    }

    if ($action === 'login' && $method === 'POST') {
        $body = request_body();
        $login = trim((string) ($body['login'] ?? ''));
        $password = (string) ($body['password'] ?? '');
        if ($login === '' || $password === '') {
            throw new ApiError(422, 'Enter your username or email and password.');
        }

        $statement = $pdo->prepare(
            'SELECT user_id, username, password_hash, full_name, email, phone, role, active
             FROM users WHERE username = :username OR email = :email LIMIT 1'
        );
        $statement->execute(['username' => $login, 'email' => strtolower($login)]);
        $user = $statement->fetch();
        if (!$user || !(bool) $user['active'] || !password_verify($password, $user['password_hash'])) {
            throw new ApiError(401, 'The username or password is incorrect.');
        }

        $student = optional_student_for_user($pdo, (int) $user['user_id']);
        $access = user_access($pdo, $user, $student);
        if ($access === 'unlinked') {
            throw new ApiError(403, 'This account does not have a student or authorised support profile.');
        }

        $update = $pdo->prepare('UPDATE users SET last_login = NOW() WHERE user_id = :user_id');
        $update->execute(['user_id' => $user['user_id']]);
        audit($pdo, (int) $user['user_id'], 'LOGIN', 'users', (string) $user['user_id'], 'Successful sign-in.');
        respond(['ok' => true, 'token' => issue_token($user), 'user' => public_user($user, $student, $access)]);
    }

    $user = authenticated_user($pdo);
    $student = optional_student_for_user($pdo, (int) $user['user_id']);
    $access = user_access($pdo, $user, $student);

    if ($action === 'me' && $method === 'GET') {
        if ($access === 'unlinked') {
            throw new ApiError(403, 'This account does not have a student or authorised support profile.');
        }
        respond(['ok' => true, 'user' => public_user($user, $student, $access)]);
    }

    if ($action === 'consented-students' && $method === 'GET') {
        if ($access !== 'staff') {
            throw new ApiError(403, 'Only authorised support staff can view consented student summaries.');
        }
        $statement = $pdo->query(
            'SELECT s.student_id, u.full_name, s.school_level, s.programme,
                    (SELECT COUNT(*) FROM indicator_values iv WHERE iv.student_id = s.student_id) AS entry_count
             FROM students s
             INNER JOIN users u ON u.user_id = s.user_id
             WHERE s.active = 1 AND s.consent_share = 1 AND u.active = 1
             ORDER BY u.full_name'
        );
        $students = $statement->fetchAll();
        foreach ($students as &$consentedStudent) {
            $consentedStudent['student_id'] = (int) $consentedStudent['student_id'];
            $consentedStudent['entry_count'] = (int) $consentedStudent['entry_count'];
        }
        unset($consentedStudent);
        respond(['ok' => true, 'students' => $students]);
    }

    if ($action === 'student-summary' && $method === 'GET') {
        if ($access !== 'staff') {
            throw new ApiError(403, 'Only authorised support staff can view student summaries.');
        }
        $requestedStudentId = filter_var($_GET['student_id'] ?? null, FILTER_VALIDATE_INT);
        if (!$requestedStudentId) {
            throw new ApiError(422, 'Choose a student to view.');
        }
        $consentCheck = $pdo->prepare(
            'SELECT s.student_id, u.full_name, s.school_level, s.programme
             FROM students s INNER JOIN users u ON u.user_id = s.user_id
             WHERE s.student_id = :student_id AND s.active = 1
               AND s.consent_share = 1 AND u.active = 1 LIMIT 1'
        );
        $consentCheck->execute(['student_id' => $requestedStudentId]);
        $consentedStudent = $consentCheck->fetch();
        if (!$consentedStudent) {
            throw new ApiError(404, 'This student is unavailable or has not consented to sharing.');
        }

        $entryQuery = $pdo->prepare(
            'SELECT iv.indicator_value_id, i.indicator_name, i.domain, i.unit, iv.value,
                    iv.period_label, iv.captured_at
             FROM indicator_values iv INNER JOIN indicators i ON i.indicator_id = iv.indicator_id
             WHERE iv.student_id = :student_id
             ORDER BY iv.period_label DESC, iv.captured_at DESC LIMIT 100'
        );
        $entryQuery->execute(['student_id' => $requestedStudentId]);
        $entries = $entryQuery->fetchAll();
        foreach ($entries as &$entry) {
            $entry['indicator_value_id'] = (int) $entry['indicator_value_id'];
            $entry['value'] = (float) $entry['value'];
        }
        unset($entry);

        $alertQuery = $pdo->prepare(
            'SELECT a.alert_id, a.severity, a.message, a.raised_at, a.acknowledged,
                    a.period_label, i.indicator_name, i.domain
             FROM alerts a LEFT JOIN indicators i ON i.indicator_id = a.indicator_id
             WHERE a.student_id = :student_id
             ORDER BY a.acknowledged ASC, a.raised_at DESC LIMIT 20'
        );
        $alertQuery->execute(['student_id' => $requestedStudentId]);
        $alerts = $alertQuery->fetchAll();
        foreach ($alerts as &$alert) {
            $alert['alert_id'] = (int) $alert['alert_id'];
            $alert['acknowledged'] = (bool) $alert['acknowledged'];
        }
        unset($alert);
        $consentedStudent['student_id'] = (int) $consentedStudent['student_id'];
        respond([
            'ok' => true,
            'student' => $consentedStudent,
            'entries' => $entries,
            'alerts' => $alerts,
        ]);
    }

    if ($action === 'acknowledge' && $method === 'POST') {
        if ($access !== 'staff') {
            throw new ApiError(403, 'Only authorised support staff can acknowledge alerts.');
        }
        $body = request_body();
        $alertId = filter_var($body['alert_id'] ?? null, FILTER_VALIDATE_INT);
        if (!$alertId) {
            throw new ApiError(422, 'Choose an alert to acknowledge.');
        }
        $statement = $pdo->prepare(
            'UPDATE alerts SET acknowledged = 1, acknowledged_by = :user_id, acknowledged_at = NOW()
             WHERE alert_id = :alert_id'
        );
        $statement->execute(['user_id' => $user['user_id'], 'alert_id' => $alertId]);
        if ($statement->rowCount() === 0) {
            throw new ApiError(404, 'The alert was not found or was already acknowledged.');
        }
        audit($pdo, (int) $user['user_id'], 'ACKNOWLEDGE', 'alerts', (string) $alertId, 'Acknowledged a wellness alert.');
        respond(['ok' => true, 'message' => 'Alert acknowledged.']);
    }

    if ($access !== 'student' || $student === null) {
        throw new ApiError(403, 'This action is available to student accounts only.');
    }
    $studentId = (int) $student['student_id'];

    if ($action === 'indicators' && $method === 'GET') {
        $statement = $pdo->query(
            'SELECT indicator_id, indicator_name, domain, unit, target, direction, frequency, description
             FROM indicators WHERE active = 1 ORDER BY domain, indicator_id'
        );
        respond(['ok' => true, 'indicators' => array_map('cast_indicator', $statement->fetchAll())]);
    }

    if ($action === 'entries' && $method === 'GET') {
        $limit = filter_var($_GET['limit'] ?? 60, FILTER_VALIDATE_INT);
        $limit = max(1, min($limit === false ? 60 : $limit, 100));
        $statement = $pdo->prepare(
            'SELECT iv.indicator_value_id, iv.indicator_id, i.indicator_name, i.domain, i.unit, i.target,
                    iv.value, iv.variance_from_target, iv.period_label, iv.captured_at
             FROM indicator_values iv
             INNER JOIN indicators i ON i.indicator_id = iv.indicator_id
             WHERE iv.student_id = :student_id
             ORDER BY iv.period_label DESC, iv.captured_at DESC, iv.indicator_value_id DESC
             LIMIT ' . $limit
        );
        $statement->execute(['student_id' => $studentId]);
        respond(['ok' => true, 'entries' => array_map('cast_entry', $statement->fetchAll())]);
    }

    if ($action === 'dashboard' && $method === 'GET') {
        $entryQuery = $pdo->prepare(
            'SELECT iv.indicator_value_id, iv.indicator_id, i.indicator_name, i.domain, i.unit, i.target,
                    iv.value, iv.variance_from_target, iv.period_label, iv.captured_at
             FROM indicator_values iv
             INNER JOIN indicators i ON i.indicator_id = iv.indicator_id
             WHERE iv.student_id = :student_id
             ORDER BY iv.period_label DESC, iv.captured_at DESC, iv.indicator_value_id DESC
             LIMIT 60'
        );
        $entryQuery->execute(['student_id' => $studentId]);
        $entries = array_map('cast_entry', $entryQuery->fetchAll());
        $latestByIndicator = [];
        $weekTotals = [];
        $weekStart = (new DateTimeImmutable('today'))->modify('-6 days')->format('Y-m-d');
        foreach ($entries as $entry) {
            if (!isset($latestByIndicator[$entry['indicator_id']])) {
                $latestByIndicator[$entry['indicator_id']] = $entry;
            }
            if ($entry['period_label'] >= $weekStart) {
                $domain = $entry['domain'];
                $weekTotals[$domain] ??= ['count' => 0, 'sum' => 0.0];
                $weekTotals[$domain]['count']++;
                $weekTotals[$domain]['sum'] += $entry['value'];
            }
        }

        $alertQuery = $pdo->prepare(
            'SELECT a.alert_id, a.severity, a.message, a.raised_at, a.acknowledged, a.period_label,
                    i.domain, i.indicator_name
             FROM alerts a LEFT JOIN indicators i ON i.indicator_id = a.indicator_id
             WHERE a.student_id = :student_id
             ORDER BY a.acknowledged ASC, a.raised_at DESC LIMIT 10'
        );
        $alertQuery->execute(['student_id' => $studentId]);
        $alerts = $alertQuery->fetchAll();
        foreach ($alerts as &$alert) {
            $alert['alert_id'] = (int) $alert['alert_id'];
            $alert['acknowledged'] = (bool) $alert['acknowledged'];
        }
        unset($alert);

        foreach ($weekTotals as &$total) {
            $total['average'] = round($total['sum'] / $total['count'], 2);
        }
        unset($total);

        respond([
            'ok' => true,
            'profile' => public_user($user, $student),
            'latest' => array_values($latestByIndicator),
            'week' => $weekTotals,
            'alerts' => $alerts,
        ]);
    }

    if ($action === 'entries' && $method === 'POST') {
        $body = request_body();
        $indicatorId = filter_var($body['indicator_id'] ?? null, FILTER_VALIDATE_INT);
        $value = filter_var($body['value'] ?? null, FILTER_VALIDATE_FLOAT);
        $period = (string) ($body['period_label'] ?? date('Y-m-d'));
        $date = DateTimeImmutable::createFromFormat('!Y-m-d', $period);
        $dateErrors = DateTimeImmutable::getLastErrors();
        if (!$indicatorId || $value === false || !is_finite((float) $value)) {
            throw new ApiError(422, 'Choose an indicator and enter a valid number.');
        }
        if (!$date || ($dateErrors !== false && ($dateErrors['warning_count'] > 0 || $dateErrors['error_count'] > 0))
            || $date->format('Y-m-d') !== $period || $period > date('Y-m-d', strtotime('+1 day'))
            || $period < date('Y-m-d', strtotime('-365 days'))) {
            throw new ApiError(422, 'Choose a valid date within the past year.');
        }

        $indicatorQuery = $pdo->prepare(
            'SELECT indicator_id, indicator_name, domain, unit, target, direction
             FROM indicators WHERE indicator_id = :id AND active = 1 LIMIT 1'
        );
        $indicatorQuery->execute(['id' => $indicatorId]);
        $indicator = $indicatorQuery->fetch();
        if (!$indicator) {
            throw new ApiError(404, 'That wellness measure is not available.');
        }

        $numericValue = (float) $value;
        $domain = $indicator['domain'];
        $maximum = match ($domain) {
            'Mood', 'Stress' => 10,
            'Sleep' => 24,
            'Fitness' => str_contains(strtolower((string) $indicator['unit']), 'minute') ? 1440 : 100000,
            'Nutrition' => 100,
            default => 100000,
        };
        if ($numericValue < 0 || $numericValue > $maximum || (in_array($domain, ['Mood', 'Stress'], true) && $numericValue < 1)) {
            throw new ApiError(422, "Enter a value within the allowed range for {$indicator['indicator_name']}.");
        }

        $termQuery = $pdo->query('SELECT term_id FROM terms WHERE active = 1 ORDER BY start_date DESC LIMIT 1');
        $termValue = $termQuery->fetchColumn();
        $termId = $termValue === false ? null : (int) $termValue;
        $target = $indicator['target'] === null ? null : (float) $indicator['target'];
        $variance = $target === null ? null : round($numericValue - $target, 2);

        $pdo->beginTransaction();
        $save = $pdo->prepare(
            'INSERT INTO indicator_values
                (indicator_id, student_id, term_id, period_label, value, variance_from_target, captured_at)
             VALUES
                (:indicator_id, :student_id, :term_id, :period_label, :value, :variance, NOW())
             ON DUPLICATE KEY UPDATE
                term_id = VALUES(term_id), value = VALUES(value),
                variance_from_target = VALUES(variance_from_target), captured_at = NOW()'
        );
        $save->execute([
            'indicator_id' => $indicatorId,
            'student_id' => $studentId,
            'term_id' => $termId,
            'period_label' => $period,
            'value' => $numericValue,
            'variance' => $variance,
        ]);
        $lookup = $pdo->prepare(
            'SELECT indicator_value_id FROM indicator_values
             WHERE indicator_id = :indicator_id AND student_id = :student_id AND period_label = :period_label LIMIT 1'
        );
        $lookup->execute([
            'indicator_id' => $indicatorId,
            'student_id' => $studentId,
            'period_label' => $period,
        ]);
        $entryId = (int) $lookup->fetchColumn();
        $alertId = create_alert_if_needed($pdo, $studentId, $indicatorId, $termId, $period, $indicator, $numericValue);
        refresh_summaries($pdo, $studentId, $termId, substr($period, 0, 7));
        audit($pdo, (int) $user['user_id'], 'UPSERT', 'indicator_values', (string) $entryId, "Logged {$indicator['indicator_name']} for {$period}.");
        $pdo->commit();

        respond([
            'ok' => true,
            'message' => 'Your wellness log has been saved.',
            'entry_id' => $entryId,
            'alert_id' => $alertId,
        ], 201);
    }

    if ($action === 'consent' && $method === 'PATCH') {
        $body = request_body();
        if (!is_bool($body['consent_share'] ?? null)) {
            throw new ApiError(422, 'Consent must be true or false.');
        }

        $update = $pdo->prepare(
            'UPDATE students SET consent_share = :consent WHERE student_id = :student_id'
        );
        $update->execute([
            'consent' => $body['consent_share'] ? 1 : 0,
            'student_id' => $studentId,
        ]);
        audit(
            $pdo,
            (int) $user['user_id'],
            'UPDATE',
            'students',
            (string) $studentId,
            'Updated counsellor data-sharing consent.'
        );
        $student = student_for_user($pdo, (int) $user['user_id']);
        respond(['ok' => true, 'student' => $student]);
    }

    if ($action === 'alerts' && $method === 'GET') {
        $statement = $pdo->prepare(
            'SELECT a.alert_id, a.severity, a.message, a.raised_at, a.acknowledged, a.period_label,
                    i.domain, i.indicator_name
             FROM alerts a LEFT JOIN indicators i ON i.indicator_id = a.indicator_id
             WHERE a.student_id = :student_id
             ORDER BY a.acknowledged ASC, a.raised_at DESC LIMIT 50'
        );
        $statement->execute(['student_id' => $studentId]);
        $alerts = $statement->fetchAll();
        foreach ($alerts as &$alert) {
            $alert['alert_id'] = (int) $alert['alert_id'];
            $alert['acknowledged'] = (bool) $alert['acknowledged'];
        }
        unset($alert);
        respond(['ok' => true, 'alerts' => $alerts]);
    }

    if ($action === 'counsellors' && $method === 'GET') {
        $statement = $pdo->query(
            'SELECT c.counsellor_id, u.full_name, u.email, u.phone, c.speciality, c.availability
             FROM counsellors c
             INNER JOIN users u ON u.user_id = c.user_id
             WHERE c.active = 1 AND u.active = 1
             ORDER BY u.full_name'
        );
        respond(['ok' => true, 'counsellors' => $statement->fetchAll()]);
    }

    throw new ApiError(404, 'The requested API action was not found.');
} catch (ApiError $error) {
    respond(['ok' => false, 'error' => $error->getMessage()], $error->status);
} catch (PDOException $error) {
    error_log('HWT database error: ' . $error->getMessage());
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }
    $status = $error->getCode() === '23000' ? 409 : 500;
    $message = $status === 409
        ? 'That username, email, or daily wellness measure is already in use.'
        : 'The wellness service could not complete the request.';
    respond(['ok' => false, 'error' => $message], $status);
} catch (Throwable $error) {
    error_log('HWT API error: ' . $error->getMessage());
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }
    respond(['ok' => false, 'error' => 'The wellness service could not complete the request.'], 500);
}
