
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `health_wellness_tracker_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `health_wellness_tracker_db`;
DROP TABLE IF EXISTS `alerts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `alerts` (
  `alert_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int(10) unsigned DEFAULT NULL,
  `indicator_id` int(10) unsigned DEFAULT NULL,
  `term_id` int(10) unsigned DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `threshold` decimal(12,2) DEFAULT NULL,
  `condition_type` enum('Above','Below','Equal') NOT NULL,
  `severity` enum('Information','Warning','Critical') NOT NULL,
  `message` text NOT NULL,
  `raised_at` datetime NOT NULL DEFAULT current_timestamp(),
  `acknowledged` tinyint(1) NOT NULL DEFAULT 0,
  `acknowledged_by` int(10) unsigned DEFAULT NULL,
  `acknowledged_at` datetime DEFAULT NULL,
  PRIMARY KEY (`alert_id`),
  UNIQUE KEY `uq_alert_period` (`student_id`,`indicator_id`,`term_id`,`period_label`),
  KEY `fk_alert_indicator` (`indicator_id`),
  KEY `fk_alert_term` (`term_id`),
  KEY `fk_alert_ack_user` (`acknowledged_by`),
  KEY `idx_alert_student` (`student_id`),
  KEY `idx_alert_severity` (`severity`),
  KEY `idx_alert_ack` (`acknowledged`),
  CONSTRAINT `fk_alert_ack_user` FOREIGN KEY (`acknowledged_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_alert_indicator` FOREIGN KEY (`indicator_id`) REFERENCES `indicators` (`indicator_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_alert_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_alert_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `audit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `audit_log` (
  `audit_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `table_name` varchar(100) DEFAULT NULL,
  `record_id` varchar(100) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`audit_id`),
  KEY `idx_audit_user` (`user_id`),
  KEY `idx_audit_action` (`action`),
  KEY `idx_audit_created` (`created_at`),
  CONSTRAINT `fk_audit_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `counselling_summary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `counselling_summary` (
  `counselling_summary_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int(10) unsigned NOT NULL,
  `term_id` int(10) unsigned DEFAULT NULL,
  `counsellor_id` int(10) unsigned DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `sessions_attended` int(10) unsigned NOT NULL DEFAULT 0,
  `sessions_missed` int(10) unsigned NOT NULL DEFAULT 0,
  `referral_source` varchar(100) DEFAULT NULL,
  `outcome` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`counselling_summary_id`),
  KEY `fk_counselling_term` (`term_id`),
  KEY `idx_counselling_student` (`student_id`),
  KEY `idx_counselling_counsellor` (`counsellor_id`),
  CONSTRAINT `fk_counselling_counsellor` FOREIGN KEY (`counsellor_id`) REFERENCES `counsellors` (`counsellor_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_counselling_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_counselling_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `counsellors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `counsellors` (
  `counsellor_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned NOT NULL,
  `speciality` varchar(150) DEFAULT NULL,
  `availability` varchar(255) DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`counsellor_id`),
  UNIQUE KEY `user_id` (`user_id`),
  KEY `idx_counsellors_active` (`active`),
  CONSTRAINT `fk_counsellors_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `dashboard_widgets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dashboard_widgets` (
  `widget_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `dashboard_id` int(10) unsigned NOT NULL,
  `widget_title` varchar(150) NOT NULL,
  `widget_type` enum('Number','Line Chart','Bar Chart','Pie Chart','Table','Gauge') NOT NULL,
  `indicator_id` int(10) unsigned DEFAULT NULL,
  `position_x` int(11) NOT NULL DEFAULT 0,
  `position_y` int(11) NOT NULL DEFAULT 0,
  `width` int(11) NOT NULL DEFAULT 1,
  `height` int(11) NOT NULL DEFAULT 1,
  `configuration` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`configuration`)),
  `active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`widget_id`),
  KEY `fk_widget_dashboard` (`dashboard_id`),
  KEY `fk_widget_indicator` (`indicator_id`),
  CONSTRAINT `fk_widget_dashboard` FOREIGN KEY (`dashboard_id`) REFERENCES `dashboards` (`dashboard_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_widget_indicator` FOREIGN KEY (`indicator_id`) REFERENCES `indicators` (`indicator_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `dashboards`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dashboards` (
  `dashboard_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `dashboard_name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `role` enum('Administrator','User') NOT NULL DEFAULT 'User',
  `owner_user_id` int(10) unsigned DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`dashboard_id`),
  KEY `idx_dashboard_role` (`role`),
  KEY `idx_dashboard_owner` (`owner_user_id`),
  CONSTRAINT `fk_dashboard_owner` FOREIGN KEY (`owner_user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `data_sources`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `data_sources` (
  `data_source_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `source_name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`data_source_id`),
  UNIQUE KEY `source_name` (`source_name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `fitness_summary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `fitness_summary` (
  `fitness_summary_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int(10) unsigned NOT NULL,
  `term_id` int(10) unsigned DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `steps` int(10) unsigned NOT NULL DEFAULT 0,
  `active_minutes` int(10) unsigned NOT NULL DEFAULT 0,
  `calories` decimal(10,2) DEFAULT NULL,
  `workouts` int(10) unsigned NOT NULL DEFAULT 0,
  `average_daily_steps` decimal(10,2) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`fitness_summary_id`),
  UNIQUE KEY `uq_fitness_period` (`student_id`,`term_id`,`period_label`),
  KEY `fk_fitness_term` (`term_id`),
  CONSTRAINT `fk_fitness_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_fitness_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `generated_reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `generated_reports` (
  `generated_report_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `report_definition_id` int(10) unsigned NOT NULL,
  `generated_by` int(10) unsigned DEFAULT NULL,
  `report_format` enum('PDF','Excel','Word','Screen') NOT NULL,
  `file_name` varchar(255) DEFAULT NULL,
  `file_path` varchar(500) DEFAULT NULL,
  `generated_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`generated_report_id`),
  KEY `fk_generated_definition` (`report_definition_id`),
  KEY `fk_generated_user` (`generated_by`),
  CONSTRAINT `fk_generated_definition` FOREIGN KEY (`report_definition_id`) REFERENCES `report_definitions` (`report_definition_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_generated_user` FOREIGN KEY (`generated_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `indicator_values`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `indicator_values` (
  `indicator_value_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `indicator_id` int(10) unsigned NOT NULL,
  `student_id` int(10) unsigned NOT NULL,
  `term_id` int(10) unsigned DEFAULT NULL,
  `data_source_id` int(10) unsigned DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `value` decimal(12,2) NOT NULL,
  `variance_from_target` decimal(12,2) DEFAULT NULL,
  `captured_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`indicator_value_id`),
  UNIQUE KEY `uq_iv_student_indicator_period` (`indicator_id`,`student_id`,`period_label`),
  KEY `fk_iv_source` (`data_source_id`),
  KEY `idx_iv_student` (`student_id`),
  KEY `idx_iv_indicator` (`indicator_id`),
  KEY `idx_iv_term` (`term_id`),
  KEY `idx_iv_captured` (`captured_at`),
  CONSTRAINT `fk_iv_indicator` FOREIGN KEY (`indicator_id`) REFERENCES `indicators` (`indicator_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_iv_source` FOREIGN KEY (`data_source_id`) REFERENCES `data_sources` (`data_source_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_iv_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_iv_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `indicators`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `indicators` (
  `indicator_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `indicator_name` varchar(150) NOT NULL,
  `domain` enum('Mood','Fitness','Sleep','Nutrition','Stress','Counselling','Social','Academic') NOT NULL,
  `unit` varchar(50) DEFAULT NULL,
  `target` decimal(12,2) DEFAULT NULL,
  `direction` enum('Above','Below','Equal') DEFAULT 'Equal',
  `frequency` enum('Daily','Weekly','Monthly','Termly') NOT NULL DEFAULT 'Daily',
  `description` text DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`indicator_id`),
  KEY `idx_indicators_domain` (`domain`),
  KEY `idx_indicators_active` (`active`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `mood_summary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mood_summary` (
  `mood_summary_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int(10) unsigned NOT NULL,
  `term_id` int(10) unsigned DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `entries_count` int(10) unsigned NOT NULL DEFAULT 0,
  `average_score` decimal(4,2) DEFAULT NULL,
  `dominant_mood` varchar(50) DEFAULT NULL,
  `low_mood_days` int(10) unsigned NOT NULL DEFAULT 0,
  `trend` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`mood_summary_id`),
  UNIQUE KEY `uq_mood_period` (`student_id`,`term_id`,`period_label`),
  KEY `fk_mood_term` (`term_id`),
  CONSTRAINT `fk_mood_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_mood_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `nutrition_summary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nutrition_summary` (
  `nutrition_summary_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int(10) unsigned NOT NULL,
  `term_id` int(10) unsigned DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `meals_logged` int(10) unsigned NOT NULL DEFAULT 0,
  `daily_water_glasses` decimal(6,2) DEFAULT NULL,
  `skipped_meals` int(10) unsigned NOT NULL DEFAULT 0,
  `junk_food_days` int(10) unsigned NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`nutrition_summary_id`),
  UNIQUE KEY `uq_nutrition_period` (`student_id`,`term_id`,`period_label`),
  KEY `fk_nutrition_term` (`term_id`),
  CONSTRAINT `fk_nutrition_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_nutrition_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `report_definitions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `report_definitions` (
  `report_definition_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `report_name` varchar(150) NOT NULL,
  `report_type` enum('Mood','Fitness','Sleep','Nutrition','Stress','Counselling','Combined') NOT NULL,
  `description` text DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`report_definition_id`),
  KEY `fk_report_creator` (`created_by`),
  KEY `idx_report_type` (`report_type`),
  CONSTRAINT `fk_report_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `scheduled_reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `scheduled_reports` (
  `scheduled_report_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `report_definition_id` int(10) unsigned NOT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `schedule_frequency` enum('Daily','Weekly','Monthly','Termly') NOT NULL,
  `next_run_at` datetime DEFAULT NULL,
  `recipient` varchar(255) DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`scheduled_report_id`),
  KEY `fk_scheduled_definition` (`report_definition_id`),
  KEY `fk_scheduled_creator` (`created_by`),
  KEY `idx_scheduled_next_run` (`next_run_at`),
  CONSTRAINT `fk_scheduled_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_scheduled_definition` FOREIGN KEY (`report_definition_id`) REFERENCES `report_definitions` (`report_definition_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `sleep_summary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sleep_summary` (
  `sleep_summary_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int(10) unsigned NOT NULL,
  `term_id` int(10) unsigned DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `average_sleep_hours` decimal(5,2) DEFAULT NULL,
  `bedtime` time DEFAULT NULL,
  `nights_below_target` int(10) unsigned NOT NULL DEFAULT 0,
  `sleep_quality` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`sleep_summary_id`),
  UNIQUE KEY `uq_sleep_period` (`student_id`,`term_id`,`period_label`),
  KEY `fk_sleep_term` (`term_id`),
  CONSTRAINT `fk_sleep_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_sleep_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `stress_summary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `stress_summary` (
  `stress_summary_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `student_id` int(10) unsigned NOT NULL,
  `term_id` int(10) unsigned DEFAULT NULL,
  `period_label` varchar(100) NOT NULL,
  `average_stress` decimal(4,2) DEFAULT NULL,
  `high_stress_days` int(10) unsigned NOT NULL DEFAULT 0,
  `coping_sessions` int(10) unsigned NOT NULL DEFAULT 0,
  `self_assessment_score` decimal(4,2) DEFAULT NULL,
  `risk_flag` enum('None','Low','Moderate','High') NOT NULL DEFAULT 'None',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`stress_summary_id`),
  UNIQUE KEY `uq_stress_period` (`student_id`,`term_id`,`period_label`),
  KEY `fk_stress_term` (`term_id`),
  CONSTRAINT `fk_stress_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON UPDATE CASCADE,
  CONSTRAINT `fk_stress_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `students`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `students` (
  `student_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned NOT NULL,
  `admission_no` varchar(50) NOT NULL,
  `gender` varchar(20) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `school_level` varchar(100) DEFAULT NULL,
  `programme` varchar(150) DEFAULT NULL,
  `consent_share` tinyint(1) NOT NULL DEFAULT 0,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`student_id`),
  UNIQUE KEY `user_id` (`user_id`),
  UNIQUE KEY `admission_no` (`admission_no`),
  KEY `idx_students_programme` (`programme`),
  KEY `idx_students_active` (`active`),
  CONSTRAINT `fk_students_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `terms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `terms` (
  `term_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `term_name` varchar(100) NOT NULL,
  `academic_year` varchar(20) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`term_id`),
  KEY `idx_terms_year` (`academic_year`),
  KEY `idx_terms_active` (`active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `users` (
  `user_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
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
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`),
  KEY `idx_users_role` (`role`),
  KEY `idx_users_profession` (`profession`),
  KEY `idx_users_active` (`active`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

