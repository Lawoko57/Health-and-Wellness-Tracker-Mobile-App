-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 30, 2026 at 11:44 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `health_wellness_tracker_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `alerts`
--

CREATE TABLE `alerts` (
  `alert_id` bigint(20) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED DEFAULT NULL,
  `indicator_id` int(10) UNSIGNED DEFAULT NULL,
  `term_id` int(10) UNSIGNED DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `threshold` decimal(12,2) DEFAULT NULL,
  `condition_type` enum('Above','Below','Equal') NOT NULL,
  `severity` enum('Information','Warning','Critical') NOT NULL,
  `message` text NOT NULL,
  `raised_at` datetime NOT NULL DEFAULT current_timestamp(),
  `acknowledged` tinyint(1) NOT NULL DEFAULT 0,
  `acknowledged_by` int(10) UNSIGNED DEFAULT NULL,
  `acknowledged_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `alerts`
--

INSERT INTO `alerts` (`alert_id`, `student_id`, `indicator_id`, `term_id`, `period_label`, `threshold`, `condition_type`, `severity`, `message`, `raised_at`, `acknowledged`, `acknowledged_by`, `acknowledged_at`) VALUES
(2, 6, 1, NULL, '2026-10-27', 7.00, 'Below', 'Critical', 'Mood Score is outside your wellness target (1 score). Consider checking in with your support network.', '2026-10-27 16:31:01', 0, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `audit_log`
--

CREATE TABLE `audit_log` (
  `audit_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `table_name` varchar(100) DEFAULT NULL,
  `record_id` varchar(100) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `audit_log`
--

INSERT INTO `audit_log` (`audit_id`, `user_id`, `action`, `table_name`, `record_id`, `description`, `ip_address`, `created_at`) VALUES
(6, 5, 'REGISTER', 'users', '5', 'Student account created.', '10.20.2.97', '2026-10-26 13:28:34'),
(7, 6, 'REGISTER', 'users', '6', 'Student account created.', '10.20.1.137', '2026-10-26 13:41:13'),
(8, 6, 'LOGIN', 'users', '6', 'Successful sign-in.', '10.20.1.137', '2026-10-26 13:42:05'),
(9, 6, 'UPSERT', 'indicator_values', '10', 'Logged Stress Score for 2026-10-27.', '10.20.1.248', '2026-10-27 13:29:02'),
(10, 6, 'UPSERT', 'indicator_values', '11', 'Logged Daily Steps for 2026-10-27.', '10.20.1.248', '2026-10-27 13:29:23'),
(11, 6, 'UPSERT', 'indicator_values', '12', 'Logged Mood Score for 2026-10-27.', '10.20.1.248', '2026-10-27 13:31:01');

-- --------------------------------------------------------

--
-- Table structure for table `counselling_summary`
--

CREATE TABLE `counselling_summary` (
  `counselling_summary_id` bigint(20) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `term_id` int(10) UNSIGNED DEFAULT NULL,
  `counsellor_id` int(10) UNSIGNED DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `sessions_attended` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `sessions_missed` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `referral_source` varchar(100) DEFAULT NULL,
  `outcome` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `counsellors`
--

CREATE TABLE `counsellors` (
  `counsellor_id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `speciality` varchar(150) DEFAULT NULL,
  `availability` varchar(255) DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `dashboards`
--

CREATE TABLE `dashboards` (
  `dashboard_id` int(10) UNSIGNED NOT NULL,
  `dashboard_name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `role` enum('Administrator','User') NOT NULL DEFAULT 'User',
  `owner_user_id` int(10) UNSIGNED DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `dashboard_widgets`
--

CREATE TABLE `dashboard_widgets` (
  `widget_id` int(10) UNSIGNED NOT NULL,
  `dashboard_id` int(10) UNSIGNED NOT NULL,
  `widget_title` varchar(150) NOT NULL,
  `widget_type` enum('Number','Line Chart','Bar Chart','Pie Chart','Table','Gauge') NOT NULL,
  `indicator_id` int(10) UNSIGNED DEFAULT NULL,
  `position_x` int(11) NOT NULL DEFAULT 0,
  `position_y` int(11) NOT NULL DEFAULT 0,
  `width` int(11) NOT NULL DEFAULT 1,
  `height` int(11) NOT NULL DEFAULT 1,
  `configuration` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`configuration`)),
  `active` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `data_sources`
--

CREATE TABLE `data_sources` (
  `data_source_id` int(10) UNSIGNED NOT NULL,
  `source_name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `data_sources`
--

INSERT INTO `data_sources` (`data_source_id`, `source_name`, `description`, `active`, `created_at`) VALUES
(1, 'Mobile App', 'Data entered through the Health & Wellness Tracker mobile application', 1, '2026-10-03 12:59:38'),
(2, 'Administrator', 'Data entered or managed by an administrator', 1, '2026-10-03 12:59:38'),
(3, 'System', 'Data generated automatically by the system', 1, '2026-10-03 12:59:38');

-- --------------------------------------------------------

--
-- Table structure for table `fitness_summary`
--

CREATE TABLE `fitness_summary` (
  `fitness_summary_id` bigint(20) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `term_id` int(10) UNSIGNED DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `steps` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `active_minutes` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `calories` decimal(10,2) DEFAULT NULL,
  `workouts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `average_daily_steps` decimal(10,2) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `fitness_summary`
--

INSERT INTO `fitness_summary` (`fitness_summary_id`, `student_id`, `term_id`, `period_label`, `steps`, `active_minutes`, `calories`, `workouts`, `average_daily_steps`, `created_at`, `updated_at`) VALUES
(1, 6, NULL, '2026-10', 4000, 0, NULL, 1, 4000.00, '2026-10-27 13:29:23', '2026-10-27 13:29:23');

-- --------------------------------------------------------

--
-- Table structure for table `generated_reports`
--

CREATE TABLE `generated_reports` (
  `generated_report_id` bigint(20) UNSIGNED NOT NULL,
  `report_definition_id` int(10) UNSIGNED NOT NULL,
  `generated_by` int(10) UNSIGNED DEFAULT NULL,
  `report_format` enum('PDF','Excel','Word','Screen') NOT NULL,
  `file_name` varchar(255) DEFAULT NULL,
  `file_path` varchar(500) DEFAULT NULL,
  `generated_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `indicators`
--

CREATE TABLE `indicators` (
  `indicator_id` int(10) UNSIGNED NOT NULL,
  `indicator_name` varchar(150) NOT NULL,
  `domain` enum('Mood','Fitness','Sleep','Nutrition','Stress','Counselling','Social','Academic') NOT NULL,
  `unit` varchar(50) DEFAULT NULL,
  `target` decimal(12,2) DEFAULT NULL,
  `direction` enum('Above','Below','Equal') DEFAULT 'Equal',
  `frequency` enum('Daily','Weekly','Monthly','Termly') NOT NULL DEFAULT 'Daily',
  `description` text DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `indicators`
--

INSERT INTO `indicators` (`indicator_id`, `indicator_name`, `domain`, `unit`, `target`, `direction`, `frequency`, `description`, `active`, `created_at`) VALUES
(1, 'Mood Score', 'Mood', 'score', 7.00, 'Above', 'Daily', 'Daily self-reported mood score from 1 to 10', 1, '2026-10-03 12:59:38'),
(2, 'Daily Steps', 'Fitness', 'steps', 8000.00, 'Above', 'Daily', 'Number of steps completed in a day', 1, '2026-10-03 12:59:38'),
(3, 'Active Minutes', 'Fitness', 'minutes', 30.00, 'Above', 'Daily', 'Minutes of physical activity', 1, '2026-10-03 12:59:38'),
(4, 'Sleep Duration', 'Sleep', 'hours', 8.00, 'Above', 'Daily', 'Hours of sleep', 1, '2026-10-03 12:59:38'),
(5, 'Water Intake', 'Nutrition', 'glasses', 8.00, 'Above', 'Daily', 'Number of glasses of water consumed', 1, '2026-10-03 12:59:38'),
(6, 'Stress Score', 'Stress', 'score', 4.00, 'Below', 'Daily', 'Self-reported stress score from 1 to 10', 1, '2026-10-03 12:59:38');

-- --------------------------------------------------------

--
-- Table structure for table `indicator_values`
--

CREATE TABLE `indicator_values` (
  `indicator_value_id` bigint(20) UNSIGNED NOT NULL,
  `indicator_id` int(10) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `term_id` int(10) UNSIGNED DEFAULT NULL,
  `data_source_id` int(10) UNSIGNED DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `value` decimal(12,2) NOT NULL,
  `variance_from_target` decimal(12,2) DEFAULT NULL,
  `captured_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `indicator_values`
--

INSERT INTO `indicator_values` (`indicator_value_id`, `indicator_id`, `student_id`, `term_id`, `data_source_id`, `period_label`, `value`, `variance_from_target`, `captured_at`) VALUES
(10, 6, 6, NULL, NULL, '2026-10-27', 3.00, -1.00, '2026-10-27 16:29:02'),
(11, 2, 6, NULL, NULL, '2026-10-27', 4000.00, -4000.00, '2026-10-27 16:29:23'),
(12, 1, 6, NULL, NULL, '2026-10-27', 1.00, -6.00, '2026-10-27 16:31:01');

-- --------------------------------------------------------

--
-- Table structure for table `mood_summary`
--

CREATE TABLE `mood_summary` (
  `mood_summary_id` bigint(20) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `term_id` int(10) UNSIGNED DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `entries_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `average_score` decimal(4,2) DEFAULT NULL,
  `dominant_mood` varchar(50) DEFAULT NULL,
  `low_mood_days` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `trend` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `mood_summary`
--

INSERT INTO `mood_summary` (`mood_summary_id`, `student_id`, `term_id`, `period_label`, `entries_count`, `average_score`, `dominant_mood`, `low_mood_days`, `trend`, `created_at`, `updated_at`) VALUES
(2, 6, NULL, '2026-10', 1, 1.00, 'Very low', 1, NULL, '2026-10-27 13:31:01', '2026-10-27 13:31:01');

-- --------------------------------------------------------

--
-- Table structure for table `nutrition_summary`
--

CREATE TABLE `nutrition_summary` (
  `nutrition_summary_id` bigint(20) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `term_id` int(10) UNSIGNED DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `meals_logged` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `daily_water_glasses` decimal(6,2) DEFAULT NULL,
  `skipped_meals` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `junk_food_days` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `report_definitions`
--

CREATE TABLE `report_definitions` (
  `report_definition_id` int(10) UNSIGNED NOT NULL,
  `report_name` varchar(150) NOT NULL,
  `report_type` enum('Mood','Fitness','Sleep','Nutrition','Stress','Counselling','Combined') NOT NULL,
  `description` text DEFAULT NULL,
  `created_by` int(10) UNSIGNED DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `scheduled_reports`
--

CREATE TABLE `scheduled_reports` (
  `scheduled_report_id` int(10) UNSIGNED NOT NULL,
  `report_definition_id` int(10) UNSIGNED NOT NULL,
  `created_by` int(10) UNSIGNED DEFAULT NULL,
  `schedule_frequency` enum('Daily','Weekly','Monthly','Termly') NOT NULL,
  `next_run_at` datetime DEFAULT NULL,
  `recipient` varchar(255) DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sleep_summary`
--

CREATE TABLE `sleep_summary` (
  `sleep_summary_id` bigint(20) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `term_id` int(10) UNSIGNED DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `average_sleep_hours` decimal(5,2) DEFAULT NULL,
  `bedtime` time DEFAULT NULL,
  `nights_below_target` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `sleep_quality` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `stress_summary`
--

CREATE TABLE `stress_summary` (
  `stress_summary_id` bigint(20) UNSIGNED NOT NULL,
  `student_id` int(10) UNSIGNED NOT NULL,
  `term_id` int(10) UNSIGNED DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `average_stress` decimal(4,2) DEFAULT NULL,
  `high_stress_days` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `coping_sessions` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `self_assessment_score` decimal(4,2) DEFAULT NULL,
  `risk_flag` enum('None','Low','Moderate','High') NOT NULL DEFAULT 'None',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `stress_summary`
--

INSERT INTO `stress_summary` (`stress_summary_id`, `student_id`, `term_id`, `period_label`, `average_stress`, `high_stress_days`, `coping_sessions`, `self_assessment_score`, `risk_flag`, `created_at`, `updated_at`) VALUES
(1, 6, NULL, '2026-10', 3.00, 0, 0, NULL, 'None', '2026-10-27 13:29:02', '2026-10-27 13:29:02');

-- --------------------------------------------------------

--
-- Table structure for table `students`
--

CREATE TABLE `students` (
  `student_id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `admission_no` varchar(50) NOT NULL,
  `gender` varchar(20) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `school_level` varchar(100) DEFAULT NULL,
  `programme` varchar(150) DEFAULT NULL,
  `consent_share` tinyint(1) NOT NULL DEFAULT 0,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `students`
--

INSERT INTO `students` (`student_id`, `user_id`, `admission_no`, `gender`, `date_of_birth`, `school_level`, `programme`, `consent_share`, `active`, `created_at`, `updated_at`) VALUES
(3, 3, '1234', NULL, NULL, NULL, NULL, 0, 1, '2026-10-03 15:18:48', '2026-10-03 15:18:48'),
(5, 5, 'HWT-17CB9FAFEF', 'Other', NULL, 'University', NULL, 0, 1, '2026-10-26 13:28:34', '2026-10-26 13:28:34'),
(6, 6, 'HWT-55D7876970', 'Other', NULL, 'University', NULL, 0, 1, '2026-10-26 13:41:13', '2026-10-26 13:41:13');

-- --------------------------------------------------------

--
-- Table structure for table `terms`
--

CREATE TABLE `terms` (
  `term_id` int(10) UNSIGNED NOT NULL,
  `term_name` varchar(100) NOT NULL,
  `academic_year` varchar(20) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(10) UNSIGNED NOT NULL,
  `username` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `email` varchar(150) NOT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `profession` varchar(100) DEFAULT NULL,
  `role` enum('Administrator','User') NOT NULL DEFAULT 'User',
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `last_login` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `username`, `password_hash`, `full_name`, `email`, `phone`, `profession`, `role`, `active`, `last_login`, `created_at`, `updated_at`) VALUES
(3, 'wokos', '$2b$12$qIt8ZZuY1SYoNtzX/n8inOaUAGVX5eEw9iX8j5SUH0Batsy1CAptu', 'thomas lawoko', 'lawoko@gmail.com', NULL, NULL, 'User', 1, '2026-10-03 18:23:02', '2026-10-03 15:18:48', '2026-10-03 15:23:02'),
(5, 'Lawoko-thomas0', '$2y$10$wmEaIDVW7ywuHn3FLUS9dOlM0VtJFu0TFYZX79WkPBOElfeRtVS56', 'Lawoko Thomas', 'thomaslawoko@gmail.com', NULL, NULL, 'User', 1, NULL, '2026-10-26 13:28:34', '2026-10-26 13:28:34'),
(6, 'wokoz', '$2y$10$AiXg4I1YVbyawFt9kIJiVeVEnKrmJ7bG34JmqyWRXVSNgz7ne/WyO', 'Lawoko', 'wokoz@gmail.com', NULL, NULL, 'User', 1, '2026-10-26 16:42:05', '2026-10-26 13:41:13', '2026-10-26 13:42:05');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `alerts`
--
ALTER TABLE `alerts`
  ADD PRIMARY KEY (`alert_id`),
  ADD UNIQUE KEY `uq_alert_period` (`student_id`,`indicator_id`,`term_id`,`period_label`),
  ADD KEY `fk_alert_indicator` (`indicator_id`),
  ADD KEY `fk_alert_term` (`term_id`),
  ADD KEY `fk_alert_ack_user` (`acknowledged_by`),
  ADD KEY `idx_alert_student` (`student_id`),
  ADD KEY `idx_alert_severity` (`severity`),
  ADD KEY `idx_alert_ack` (`acknowledged`);

--
-- Indexes for table `audit_log`
--
ALTER TABLE `audit_log`
  ADD PRIMARY KEY (`audit_id`),
  ADD KEY `idx_audit_user` (`user_id`),
  ADD KEY `idx_audit_action` (`action`),
  ADD KEY `idx_audit_created` (`created_at`);

--
-- Indexes for table `counselling_summary`
--
ALTER TABLE `counselling_summary`
  ADD PRIMARY KEY (`counselling_summary_id`),
  ADD KEY `fk_counselling_term` (`term_id`),
  ADD KEY `idx_counselling_student` (`student_id`),
  ADD KEY `idx_counselling_counsellor` (`counsellor_id`);

--
-- Indexes for table `counsellors`
--
ALTER TABLE `counsellors`
  ADD PRIMARY KEY (`counsellor_id`),
  ADD UNIQUE KEY `user_id` (`user_id`),
  ADD KEY `idx_counsellors_active` (`active`);

--
-- Indexes for table `dashboards`
--
ALTER TABLE `dashboards`
  ADD PRIMARY KEY (`dashboard_id`),
  ADD KEY `idx_dashboard_role` (`role`),
  ADD KEY `idx_dashboard_owner` (`owner_user_id`);

--
-- Indexes for table `dashboard_widgets`
--
ALTER TABLE `dashboard_widgets`
  ADD PRIMARY KEY (`widget_id`),
  ADD KEY `fk_widget_dashboard` (`dashboard_id`),
  ADD KEY `fk_widget_indicator` (`indicator_id`);

--
-- Indexes for table `data_sources`
--
ALTER TABLE `data_sources`
  ADD PRIMARY KEY (`data_source_id`),
  ADD UNIQUE KEY `source_name` (`source_name`);

--
-- Indexes for table `fitness_summary`
--
ALTER TABLE `fitness_summary`
  ADD PRIMARY KEY (`fitness_summary_id`),
  ADD UNIQUE KEY `uq_fitness_period` (`student_id`,`term_id`,`period_label`),
  ADD KEY `fk_fitness_term` (`term_id`);

--
-- Indexes for table `generated_reports`
--
ALTER TABLE `generated_reports`
  ADD PRIMARY KEY (`generated_report_id`),
  ADD KEY `fk_generated_definition` (`report_definition_id`),
  ADD KEY `fk_generated_user` (`generated_by`);

--
-- Indexes for table `indicators`
--
ALTER TABLE `indicators`
  ADD PRIMARY KEY (`indicator_id`),
  ADD KEY `idx_indicators_domain` (`domain`),
  ADD KEY `idx_indicators_active` (`active`);

--
-- Indexes for table `indicator_values`
--
ALTER TABLE `indicator_values`
  ADD PRIMARY KEY (`indicator_value_id`),
  ADD UNIQUE KEY `uq_iv_student_indicator_period` (`indicator_id`,`student_id`,`period_label`),
  ADD KEY `fk_iv_source` (`data_source_id`),
  ADD KEY `idx_iv_student` (`student_id`),
  ADD KEY `idx_iv_indicator` (`indicator_id`),
  ADD KEY `idx_iv_term` (`term_id`),
  ADD KEY `idx_iv_captured` (`captured_at`);

--
-- Indexes for table `mood_summary`
--
ALTER TABLE `mood_summary`
  ADD PRIMARY KEY (`mood_summary_id`),
  ADD UNIQUE KEY `uq_mood_period` (`student_id`,`term_id`,`period_label`),
  ADD KEY `fk_mood_term` (`term_id`);

--
-- Indexes for table `nutrition_summary`
--
ALTER TABLE `nutrition_summary`
  ADD PRIMARY KEY (`nutrition_summary_id`),
  ADD UNIQUE KEY `uq_nutrition_period` (`student_id`,`term_id`,`period_label`),
  ADD KEY `fk_nutrition_term` (`term_id`);

--
-- Indexes for table `report_definitions`
--
ALTER TABLE `report_definitions`
  ADD PRIMARY KEY (`report_definition_id`),
  ADD KEY `fk_report_creator` (`created_by`),
  ADD KEY `idx_report_type` (`report_type`);

--
-- Indexes for table `scheduled_reports`
--
ALTER TABLE `scheduled_reports`
  ADD PRIMARY KEY (`scheduled_report_id`),
  ADD KEY `fk_scheduled_definition` (`report_definition_id`),
  ADD KEY `fk_scheduled_creator` (`created_by`),
  ADD KEY `idx_scheduled_next_run` (`next_run_at`);

--
-- Indexes for table `sleep_summary`
--
ALTER TABLE `sleep_summary`
  ADD PRIMARY KEY (`sleep_summary_id`),
  ADD UNIQUE KEY `uq_sleep_period` (`student_id`,`term_id`,`period_label`),
  ADD KEY `fk_sleep_term` (`term_id`);

--
-- Indexes for table `stress_summary`
--
ALTER TABLE `stress_summary`
  ADD PRIMARY KEY (`stress_summary_id`),
  ADD UNIQUE KEY `uq_stress_period` (`student_id`,`term_id`,`period_label`),
  ADD KEY `fk_stress_term` (`term_id`);

--
-- Indexes for table `students`
--
ALTER TABLE `students`
  ADD PRIMARY KEY (`student_id`),
  ADD UNIQUE KEY `user_id` (`user_id`),
  ADD UNIQUE KEY `admission_no` (`admission_no`),
  ADD KEY `idx_students_programme` (`programme`),
  ADD KEY `idx_students_active` (`active`);

--
-- Indexes for table `terms`
--
ALTER TABLE `terms`
  ADD PRIMARY KEY (`term_id`),
  ADD KEY `idx_terms_year` (`academic_year`),
  ADD KEY `idx_terms_active` (`active`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_users_role` (`role`),
  ADD KEY `idx_users_profession` (`profession`),
  ADD KEY `idx_users_active` (`active`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `alerts`
--
ALTER TABLE `alerts`
  MODIFY `alert_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `audit_log`
--
ALTER TABLE `audit_log`
  MODIFY `audit_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `counselling_summary`
--
ALTER TABLE `counselling_summary`
  MODIFY `counselling_summary_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `counsellors`
--
ALTER TABLE `counsellors`
  MODIFY `counsellor_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `dashboards`
--
ALTER TABLE `dashboards`
  MODIFY `dashboard_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `dashboard_widgets`
--
ALTER TABLE `dashboard_widgets`
  MODIFY `widget_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `data_sources`
--
ALTER TABLE `data_sources`
  MODIFY `data_source_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `fitness_summary`
--
ALTER TABLE `fitness_summary`
  MODIFY `fitness_summary_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `generated_reports`
--
ALTER TABLE `generated_reports`
  MODIFY `generated_report_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `indicators`
--
ALTER TABLE `indicators`
  MODIFY `indicator_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `indicator_values`
--
ALTER TABLE `indicator_values`
  MODIFY `indicator_value_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `mood_summary`
--
ALTER TABLE `mood_summary`
  MODIFY `mood_summary_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `nutrition_summary`
--
ALTER TABLE `nutrition_summary`
  MODIFY `nutrition_summary_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `report_definitions`
--
ALTER TABLE `report_definitions`
  MODIFY `report_definition_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `scheduled_reports`
--
ALTER TABLE `scheduled_reports`
  MODIFY `scheduled_report_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sleep_summary`
--
ALTER TABLE `sleep_summary`
  MODIFY `sleep_summary_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `stress_summary`
--
ALTER TABLE `stress_summary`
  MODIFY `stress_summary_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `students`
--
ALTER TABLE `students`
  MODIFY `student_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `terms`
--
ALTER TABLE `terms`
  MODIFY `term_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `alerts`
--
ALTER TABLE `alerts`
  ADD CONSTRAINT `fk_alert_ack_user` FOREIGN KEY (`acknowledged_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_alert_indicator` FOREIGN KEY (`indicator_id`) REFERENCES `indicators` (`indicator_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_alert_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_alert_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `audit_log`
--
ALTER TABLE `audit_log`
  ADD CONSTRAINT `fk_audit_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `counselling_summary`
--
ALTER TABLE `counselling_summary`
  ADD CONSTRAINT `fk_counselling_counsellor` FOREIGN KEY (`counsellor_id`) REFERENCES `counsellors` (`counsellor_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_counselling_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_counselling_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `counsellors`
--
ALTER TABLE `counsellors`
  ADD CONSTRAINT `fk_counsellors_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON UPDATE CASCADE;

--
-- Constraints for table `dashboards`
--
ALTER TABLE `dashboards`
  ADD CONSTRAINT `fk_dashboard_owner` FOREIGN KEY (`owner_user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `dashboard_widgets`
--
ALTER TABLE `dashboard_widgets`
  ADD CONSTRAINT `fk_widget_dashboard` FOREIGN KEY (`dashboard_id`) REFERENCES `dashboards` (`dashboard_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_widget_indicator` FOREIGN KEY (`indicator_id`) REFERENCES `indicators` (`indicator_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `fitness_summary`
--
ALTER TABLE `fitness_summary`
  ADD CONSTRAINT `fk_fitness_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_fitness_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `generated_reports`
--
ALTER TABLE `generated_reports`
  ADD CONSTRAINT `fk_generated_definition` FOREIGN KEY (`report_definition_id`) REFERENCES `report_definitions` (`report_definition_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_generated_user` FOREIGN KEY (`generated_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `indicator_values`
--
ALTER TABLE `indicator_values`
  ADD CONSTRAINT `fk_iv_indicator` FOREIGN KEY (`indicator_id`) REFERENCES `indicators` (`indicator_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_iv_source` FOREIGN KEY (`data_source_id`) REFERENCES `data_sources` (`data_source_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_iv_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_iv_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `mood_summary`
--
ALTER TABLE `mood_summary`
  ADD CONSTRAINT `fk_mood_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_mood_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `nutrition_summary`
--
ALTER TABLE `nutrition_summary`
  ADD CONSTRAINT `fk_nutrition_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_nutrition_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `report_definitions`
--
ALTER TABLE `report_definitions`
  ADD CONSTRAINT `fk_report_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `scheduled_reports`
--
ALTER TABLE `scheduled_reports`
  ADD CONSTRAINT `fk_scheduled_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_scheduled_definition` FOREIGN KEY (`report_definition_id`) REFERENCES `report_definitions` (`report_definition_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `sleep_summary`
--
ALTER TABLE `sleep_summary`
  ADD CONSTRAINT `fk_sleep_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_sleep_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `stress_summary`
--
ALTER TABLE `stress_summary`
  ADD CONSTRAINT `fk_stress_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_stress_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `students`
--
ALTER TABLE `students`
  ADD CONSTRAINT `fk_students_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
