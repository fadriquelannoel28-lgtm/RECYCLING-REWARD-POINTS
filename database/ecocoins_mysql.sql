SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS `ecocoins_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `ecocoins_db`;

DROP TABLE IF EXISTS `password_reset_codes`;
DROP TABLE IF EXISTS `contact_messages`;
DROP TABLE IF EXISTS `redemptions`;
DROP TABLE IF EXISTS `transactions`;
DROP TABLE IF EXISTS `login_attempts`;
DROP TABLE IF EXISTS `stations`;
DROP TABLE IF EXISTS `rewards`;
DROP TABLE IF EXISTS `materials`;
DROP TABLE IF EXISTS `users`;

CREATE TABLE `users` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(150) NOT NULL,
  `email` VARCHAR(150) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `role` VARCHAR(30) NOT NULL DEFAULT 'resident',
  `qr_code` VARCHAR(50) NOT NULL,
  `points` INT NOT NULL DEFAULT 0,
  `status` VARCHAR(30) NOT NULL DEFAULT 'active',
  `station_name` VARCHAR(150) NOT NULL DEFAULT 'Barangay Pinagkawitan, Lipa City',
  `claim_timeout_until` DATETIME NULL DEFAULT NULL,
  `cancel_count` INT NOT NULL DEFAULT 0,
  `is_verified` TINYINT(1) NOT NULL DEFAULT 0,
  `verification_status` VARCHAR(30) NOT NULL DEFAULT 'unverified',
  `first_name` VARCHAR(60) NOT NULL DEFAULT '',
  `middle_name` VARCHAR(60) NOT NULL DEFAULT '',
  `last_name` VARCHAR(60) NOT NULL DEFAULT '',
  `birthday` VARCHAR(20) NOT NULL DEFAULT '',
  `gender` VARCHAR(30) NOT NULL DEFAULT '',
  `contact_number` VARCHAR(30) NOT NULL DEFAULT '',
  `address` VARCHAR(255) NOT NULL DEFAULT '',
  `province` VARCHAR(100) NOT NULL DEFAULT '',
  `city` VARCHAR(100) NOT NULL DEFAULT '',
  `barangay` VARCHAR(100) NOT NULL DEFAULT '',
  `zip_code` VARCHAR(10) NOT NULL DEFAULT '',
  `id_type` VARCHAR(60) NOT NULL DEFAULT '',
  `id_image` LONGTEXT NULL,
  `id_back_image` LONGTEXT NULL,
  `profile_image` LONGTEXT NULL,
  `face_image` LONGTEXT NULL,
  `face_descriptor` LONGTEXT NULL,
  `verified_at` DATETIME NULL DEFAULT NULL,
  `verification_notes` VARCHAR(500) NOT NULL DEFAULT '',
  `verify_cooldown_until` DATETIME NULL DEFAULT NULL,
  `failed_login_attempts` INT NOT NULL DEFAULT 0,
  `lockout_until` DATETIME NULL DEFAULT NULL,
  `last_login_at` DATETIME NULL DEFAULT NULL,
  `created_at` DATETIME NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`),
  UNIQUE KEY `uq_users_qr_code` (`qr_code`),
  KEY `idx_users_role_verified` (`role`, `is_verified`),
  KEY `idx_users_barangay` (`barangay`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `materials` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(100) NOT NULL,
  `category` VARCHAR(80) NOT NULL,
  `points_per_unit` INT NOT NULL,
  `unit` VARCHAR(30) NOT NULL DEFAULT 'piece',
  `status` VARCHAR(30) NOT NULL DEFAULT 'active',
  PRIMARY KEY (`id`),
  KEY `idx_materials_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `rewards` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(150) NOT NULL,
  `category` VARCHAR(80) NOT NULL,
  `points_required` INT NOT NULL,
  `stock` INT NOT NULL DEFAULT 50,
  `partner_name` VARCHAR(120) NOT NULL DEFAULT '',
  `status` VARCHAR(30) NOT NULL DEFAULT 'available',
  PRIMARY KEY (`id`),
  KEY `idx_rewards_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `stations` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `station_code` VARCHAR(40) NOT NULL,
  `station_name` VARCHAR(150) NOT NULL,
  `location` VARCHAR(200) NOT NULL,
  `barangay` VARCHAR(100) NOT NULL,
  `city` VARCHAR(100) NOT NULL,
  `assigned_staff` VARCHAR(150) NOT NULL DEFAULT '',
  `status` VARCHAR(30) NOT NULL DEFAULT 'active',
  `created_at` DATETIME NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_stations_code` (`station_code`),
  KEY `idx_stations_barangay` (`barangay`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `transactions` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `user_id` INT NOT NULL,
  `material_id` INT NULL DEFAULT NULL,
  `material_name` VARCHAR(100) NOT NULL,
  `quantity` INT NOT NULL,
  `points_earned` INT NOT NULL,
  `receipt_no` VARCHAR(50) NOT NULL,
  `created_at` DATETIME NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_transactions_user_id` (`user_id`),
  KEY `idx_transactions_material_id` (`material_id`),
  KEY `idx_transactions_receipt_no` (`receipt_no`),
  CONSTRAINT `fk_transactions_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_transactions_material`
    FOREIGN KEY (`material_id`) REFERENCES `materials` (`id`)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `redemptions` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `user_id` INT NOT NULL,
  `reward_id` INT NOT NULL,
  `reward_title` VARCHAR(150) NOT NULL,
  `points_spent` INT NOT NULL,
  `redemption_code` VARCHAR(50) NOT NULL,
  `status` VARCHAR(30) NOT NULL DEFAULT 'claimed',
  `created_at` DATETIME NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_redemptions_user_id` (`user_id`),
  KEY `idx_redemptions_reward_id` (`reward_id`),
  KEY `idx_redemptions_code` (`redemption_code`),
  CONSTRAINT `fk_redemptions_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_redemptions_reward`
    FOREIGN KEY (`reward_id`) REFERENCES `rewards` (`id`)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `login_attempts` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `email` VARCHAR(150) NOT NULL,
  `ip_address` VARCHAR(64) NOT NULL,
  `success` TINYINT(1) NOT NULL DEFAULT 0,
  `reason` VARCHAR(80) NOT NULL DEFAULT '',
  `created_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_login_attempts_email` (`email`),
  KEY `idx_login_attempts_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `contact_messages` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `user_id` INT NULL DEFAULT NULL,
  `resident_name` VARCHAR(150) NOT NULL DEFAULT '',
  `resident_email` VARCHAR(150) NOT NULL DEFAULT '',
  `barangay` VARCHAR(100) NOT NULL DEFAULT '',
  `subject` VARCHAR(150) NOT NULL,
  `message` TEXT NOT NULL,
  `email_sent` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` DATETIME NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_contact_messages_user_id` (`user_id`),
  CONSTRAINT `fk_contact_messages_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `password_reset_codes` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `user_id` INT NULL DEFAULT NULL,
  `email` VARCHAR(150) NOT NULL,
  `code_hash` VARCHAR(255) NOT NULL,
  `expires_at` DATETIME NOT NULL,
  `attempts` INT NOT NULL DEFAULT 0,
  `used` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_password_reset_user_id` (`user_id`),
  KEY `idx_password_reset_email` (`email`),
  CONSTRAINT `fk_password_reset_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `users` (`id`, `full_name`, `email`, `password`, `role`, `qr_code`, `points`, `status`, `station_name`, `claim_timeout_until`, `cancel_count`, `is_verified`, `verification_status`, `first_name`, `middle_name`, `last_name`, `birthday`, `gender`, `contact_number`, `address`, `province`, `city`, `barangay`, `zip_code`, `id_type`, `id_image`, `id_back_image`, `profile_image`, `face_image`, `face_descriptor`, `verified_at`, `verification_notes`, `verify_cooldown_until`, `failed_login_attempts`, `lockout_until`, `last_login_at`, `created_at`) VALUES
(1, 'Admin Officer', 'admin@ecocoins.ph', 'scrypt:32768:8:1$tmJRERugOkaiJKfR$ea6f46980104f45bbfd88aa1bf33e04162fc935cb762b57948cda84ff18b815c2a60d92b4c47dd68b45b85e20573efb07db4e1fe68d3eed9c064df54896ca8b7', 'admin', 'ECO-ADM-0001', 0, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, '2026-11-28 09:39:24', '2026-10-01 08:00:00'),
(2, 'Eduardo Santos', 'eduardo.santos@example.com', 'scrypt:32768:8:1$zRmGvXSAvdd9VSVz$c0eb0732113c4612d74bca0c96430984608329e21a6d188e218f2f03091d0f2e644473f8ba6fa6d23e50d24820866a932773acb7566911f392b6cc5474ae4e7a', 'resident', 'ECO-RES-88219', 450, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-10 09:30:00'),
(3, 'Noel Fadriquelan', 'maria@example.com', 'scrypt:32768:8:1$iIXpZ2yBkirDTV2F$cb4e32d6dccc0c36ef0fd63aa85a4e20735d141afa12c013b3e416da53d64395c7eae3f108c0e32171ea28838a4fabf0ff7bf34d0b27fdf5f40e7ebddb74f21c', 'resident', 'ECO-RES-10492', 690, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 1, 'verified', 'Noel', '', 'Fadriquelan', '2009-02-10', 'Male', '09123456789', '0014 Purok 1', 'Batangas', 'City of Lipa', 'Pinagkawitan', '4217', 'National ID', '/static/uploads/ids/id_front_3_1795843428.png', '/static/uploads/ids/id_back_3_1795843428.png', NULL, '/static/uploads/faces/resident_3.jpg', '[-0.10389812539021175,0.009877804821978012,0.04474004606405894,-0.01860029095162948,-0.007516737484062712,-0.08801334723830223,0.04514352045953274,-0.07414147506157558,0.1902836561203003,-0.08888095493117969,0.3214540233214696,0.007023057628733416,-0.19983160495758057,-0.13267188146710396,-0.023699137692650158,0.14283018559217453,-0.15148122608661652,-0.15588796138763428,-0.0940796285867691,0.006572714230666558,0.09623416140675545,-0.029242847425242264,0.013497640533993641,0.03498015397538742,-0.10843358561396599,-0.36310753722985584,-0.07856571301817894,-0.09877612565954526,-0.009319330410410961,-0.09000205496946971,0.0507595706731081,0.044169485569000244,-0.21562142173449197,-0.043476333220799766,-0.03186826376865307,0.02113093404720227,-0.04251655004918575,-0.04537827707827091,0.22141331434249878,0.039475262785951294,-0.2695724020401637,-0.014646455645561218,-0.0372792799025774,0.28843270242214203,0.18388730784257254,0.004684792656917125,0.030596780280272167,-0.09626948088407516,0.08957397068540256,-0.2251221388578415,0.009813552411894003,0.160162682334582,0.07202476635575294,0.04671170562505722,0.01491842232644558,-0.105720700075229,-0.007247415992120902,0.09599808106819789,-0.16110546390215555,0.06531139276921749,-0.021643742298086483,-0.0910543662806352,-0.03267462862034639,-0.08379228413105011,0.20985464751720428,0.05477638232211272,-0.15724642326434454,-0.11801224574446678,0.16972912847995758,-0.15789961566527685,-0.08779845138390859,0.08592679599920909,-0.17368839432795843,-0.2621414413054784,-0.3385205815235774,0.0323319515834252,0.4489201307296753,0.04511097880701224,-0.23114074766635895,0.04773326714833578,-0.05694700715442499,-0.022568670411904652,0.09913199519117673,0.2303419510523478,0.019051547162234783,0.07954321553309758,-0.0930275892217954,-0.014003936046113571,0.2263615926106771,-0.03634502335141102,-0.09435483440756798,0.24365117400884628,-0.0580045897513628,0.04723393420378367,0.041012256095806755,0.031089602038264275,0.001791395867864291,0.011494538048282266,-0.13474702835083008,-0.023956116909782093,0.024300407618284225,-0.04076114110648632,-0.052879769975940384,0.07515937586625417,-0.10010604560375214,0.14682854463656744,0.03641324738661448,0.050815376763542495,0.008454928174614906,0.004209084707933168,-0.0662667490541935,-0.08958599592248599,0.09964233761032422,-0.2050334339340528,0.24815896898508072,0.2013816386461258,0.07820721839865048,0.12831870963176092,0.06425352580845356,0.05608469434082508,-0.019637363962829113,0.013508310231069723,-0.1994024639328321,0.0045852884504711255,0.032460205256938934,0.005872399779036641,0.07344107454021771,-0.02597643466045459]', '2026-11-28 13:30:17', 'Confirmed by Barangay Staff', NULL, 0, NULL, '2026-11-28 13:20:41', '2026-10-12 11:20:00'),
(4, 'Theresa Ramos', 'theresa@example.com', 'scrypt:32768:8:1$XosbhZ3vK4blGnW7$0eee28ddab92748790f523d2d0ec9f005ce35098317b6b3a33564146bb56493bd5adb1deabfb577c5c4b971337de1247b65f6cc3ac01a038ddc6149c1e926780', 'resident', 'ECO-RES-29381', 960, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', 'Pinagkawitan', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, '2026-11-19 10:55:11', '2026-10-14 14:15:00'),
(5, 'Cathrine Santos', 'cathrine@example.com', 'scrypt:32768:8:1$OCLFuCC13gw7wzcG$b45aba2c9c78d6a5b89744f7788562726dff16bc8955c26397b038b2233d6152963acf2bb9ae968c3cc5a6815f21dde53a7f3f638e9130cd673cb54bf49af72b', 'resident', 'ECO-RES-50123', 755, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-15 16:40:00'),
(7, 'Barangay Staff', 'staff@ecocoins.ph', 'scrypt:32768:8:1$T8fLe7U9NaDiK2U8$29af31857abef381104c23f34621758ca1b4e7fd7f2a1fa7cfc40f7bd2d360b05438bf70fff5457304e202f7776aa18c031285d5074c9a82f9f0a161023001b2', 'staff', 'ECO-STF-0001', 0, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, '2026-11-28 09:09:55', '2026-10-02 08:00:00'),
(9, 'Juan Dela Cruz', 'juan.delacruz@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30101', 350, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-15 08:30:00'),
(10, 'Maria Clara De los Santos', 'maria.delossantos@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30102', 720, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-15 09:15:00'),
(11, 'Jose Rizalino Mercado', 'jose.mercado@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30103', 540, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-16 10:00:00'),
(12, 'Angela Mae Garcia', 'angela.garcia@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30104', 285, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-16 11:20:00'),
(13, 'Gabriel Paolo Mendoza', 'gabriel.mendoza@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30105', 930, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-17 08:45:00'),
(14, 'Beatrice Nicole Reyes', 'beatrice.reyes@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30106', 418, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-17 13:10:00'),
(15, 'Christian Dave Bautista', 'christian.bautista@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30107', 650, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-18 09:05:00'),
(16, 'Danica Joy Fernandez', 'danica.fernandez@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30108', 165, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-18 14:30:00'),
(17, 'Emmanuel Luis Cruz', 'emmanuel.cruz@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30109', 980, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-19 10:15:00'),
(18, 'Frances Diana Villanueva', 'frances.villanueva@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30110', 320, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-19 15:40:00'),
(19, 'Gerald Ryan Ramos', 'gerald.ramos@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30111', 470, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-20 08:25:00'),
(20, 'Hannah Patricia Castro', 'hannah.castro@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30112', 810, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-20 11:50:00'),
(21, 'Ian Joseph Aquino', 'ian.aquino@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30113', 270, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-21 09:40:00'),
(22, 'Jasmine Rose Salazar', 'jasmine.salazar@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30114', 610, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-21 14:15:00'),
(24, 'Kimberly Ann Morales', 'kimberly.morales@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30116', 390, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-22 16:05:00'),
(25, 'Lorenzo Miguel Soriano', 'lorenzo.soriano@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30117', 740, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-23 08:50:00'),
(26, 'Maricar Lopez Pascual', 'maricar.pascual@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30118', 510, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-23 13:35:00'),
(27, 'Nathaniel David Tolentino', 'nathaniel.tolentino@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30119', 180, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-24 09:10:00'),
(28, 'Olivia Grace Domingo', 'olivia.domingo@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30120', 850, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-24 15:20:00'),
(29, 'Patrick James Cortez', 'patrick.cortez@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30121', 462, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-25 10:45:00'),
(30, 'Queenie May Alcantara', 'queenie.alcantara@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30122', 670, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-25 14:00:00'),
(31, 'Rafael Vincent Valdez', 'rafael.valdez@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30123', 290, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-26 08:15:00'),
(32, 'Stephanie Joy Manalo', 'stephanie.manalo@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30124', 920, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-26 11:30:00'),
(33, 'Tristan Angelo Miranda', 'tristan.miranda@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30125', 360, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-27 09:25:00'),
(34, 'Vanessa Marie Pineda', 'vanessa.pineda@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30126', 580, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-27 15:10:00'),
(35, 'William Alexander De Leon', 'william.deleon@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30127', 770, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-28 10:05:00'),
(36, 'Xyriel Faye Guinto', 'xyriel.guinto@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30128', 240, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-28 14:40:00'),
(37, 'Yuri Sebastian Ocampo', 'yuri.ocampo@example.com', 'scrypt:32768:8:1$vdqj2ECyGDqOmXsE$704b318e052906f16fe447eacf189ae27319cf5277ac5515f1ef7c03e305b48c21ebda31e97026230442747304ff72b8a8e72d56e13ffa0830b16882d2a1d7c0', 'resident', 'ECO-RES-30129', 610, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', '', '', '', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-10-29 08:40:00'),
(41, 'Stepp Haney', 'example@gmail.com', 'scrypt:32768:8:1$5RSl0mOrPL4ItSP0$e9b3c2cb395cee814553db2a29753c1c52db787c7474754c3d7d61d737bfc6ae632a0e9f149b6074f64ec1330a524b2f8486a6c140466bc88297f4e91b70fabf', 'resident', 'ECO-RES-74890', 0, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', 'Stepp', '', 'Haney', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, NULL, '2026-11-20 23:33:55'),
(47, 'noel fadriquelan', 'fadriquelannoel28@gmail.com', 'scrypt:32768:8:1$0opmCdg55lG37Ejv$c54001aa741a3f76d418695cc403f4f79bdbcf6b6b13b4528ff4998dcf32579549cd8907f9cdc91df119224cd07c982f956c4cf22527f160f8921ab1b1c5705c', 'resident', 'ECO-RES-29137', 0, 'active', 'Barangay Pinagkawitan, Lipa City', NULL, 0, 0, 'unverified', 'noel', '', 'fadriquelan', '', '', '', '', '', '', '', '', '', NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, 0, NULL, '2026-11-28 09:23:08', '2026-11-28 08:53:51');

INSERT INTO `materials` (`id`, `name`, `category`, `points_per_unit`, `unit`, `status`) VALUES
(1, 'Plastic Bottle', 'Plastic', 5, 'piece', 'active'),
(2, 'Can', 'Metal', 8, 'piece', 'active'),
(4, 'Cardboard / Paper', 'Paper', 4, 'kg', 'active'),
(5, 'Metal', 'Metal Cans', 5, 'kg', 'active'),
(6, 'Copper', 'Electronic Waste', 12, 'bundle', 'active');

INSERT INTO `rewards` (`id`, `title`, `category`, `points_required`, `stock`, `partner_name`, `status`) VALUES
(19, '1kg Sinandomeng Rice (Bigas)', 'Food Staples', 300, 79, 'Barangay Food Bank', 'available'),
(20, '5kg Dinorado Rice (Bigas)', 'Food Staples', 1400, 39, 'Barangay Food Bank', 'available'),
(21, 'Delata Pack (2 Sardinas + 1 Corned Beef)', 'Canned Goods', 250, 72, 'Barangay Relief Hub', 'available'),
(22, 'EcoCoins Heavy-Duty Payong (Umbrella)', 'Merchandise', 450, 50, 'Barangay Green Store', 'available'),
(23, 'Eco Tote Bag (Reusable)', 'Merchandise', 200, 94, 'Barangay Green Store', 'available'),
(24, 'Noodles & Coffee Bundle (3 Noodles + 3 Coffee)', 'Food Staples', 180, 76, 'Barangay Food Bank', 'available'),
(25, 'Family Hygiene Kit (Bath Soap, Detergent, Toothpaste)', 'Household', 350, 59, 'Barangay Health Center', 'available'),
(26, 'Stainless Water Tumbler (500ml)', 'Merchandise', 500, 43, 'Barangay Green Store', 'available'),
(27, 'Paper Bag', 'Household', 100, 0, 'Brgy. Pinagkawitan', 'available');

INSERT INTO `stations` (`id`, `station_code`, `station_name`, `location`, `barangay`, `city`, `assigned_staff`, `status`, `created_at`) VALUES
(1, 'STN-LP-01', 'Pinagkawitan Collection Hub', 'Barangay Pinagkawitan, Lipa City', 'Pinagkawitan', 'Lipa City', 'Barangay Staff', 'active', '2026-10-02 08:00:00');

INSERT INTO `transactions` (`id`, `user_id`, `material_id`, `material_name`, `quantity`, `points_earned`, `receipt_no`, `created_at`) VALUES
(1, 2, 1, 'Plastic Bottle', 2, 10, 'REC-20261022-01', '2026-10-22 10:24:00'),
(2, 2, 2, 'Can', 1, 8, 'REC-20261021-02', '2026-10-21 16:32:00'),
(3, 2, 1, 'Plastic Bottle', 2, 10, 'REC-20261019-03', '2026-10-19 11:20:00'),
(4, 2, 2, 'Can', 3, 24, 'REC-20261018-04', '2026-10-18 15:15:00'),
(5, 2, 1, 'Plastic Bottle', 1, 5, 'REC-20261016-05', '2026-10-16 09:40:00'),
(6, 3, 1, 'Plastic Bottle', 2, 10, 'REC-20261022-06', '2026-10-22 10:24:00'),
(7, 4, 2, 'Can', 3, 24, 'REC-20261022-07', '2026-10-22 10:11:00'),
(8, 5, 1, 'Plastic Bottle', 4, 20, 'REC-20261022-08', '2026-10-22 09:52:00'),
(10, 2, 1, 'Plastic Bottle', 4, 20, 'REC-20261031-4998', '2026-10-31 08:02:17'),
(11, 12, 1, 'Plastic Bottle', 1, 5, 'REC-20261101-3090', '2026-11-01 07:52:04'),
(12, 3, 2, 'Can', 2, 16, 'REC-20261101-4748', '2026-11-01 07:52:32'),
(13, 14, 4, 'Cardboard / Paper', 2, 8, 'REC-20261101-6468', '2026-11-01 07:52:46'),
(14, 22, 1, 'Plastic Bottle', 4, 20, 'REC-20261101-5758', '2026-11-01 07:53:19'),
(15, 13, 2, 'Can', 5, 40, 'REC-20261101-6633', '2026-11-01 07:53:26'),
(16, 16, 1, 'Plastic Bottle', 3, 15, 'REC-20261101-1442', '2026-11-01 07:53:33'),
(17, 15, 4, 'Cardboard / Paper', 5, 20, 'REC-20261101-4202', '2026-11-01 07:53:41'),
(18, 5, 1, 'Plastic Bottle', 3, 15, 'REC-20261101-2589', '2026-11-01 07:53:46'),
(19, 3, 1, 'Plastic Bottle', 1, 5, 'REC-20261101-4695', '2026-11-01 21:12:19'),
(20, 3, 1, 'Plastic Bottle', 1, 5, 'REC-20261101-4533', '2026-11-01 21:21:08'),
(21, 3, 1, 'Plastic Bottle', 1, 5, 'REC-20261101-7944', '2026-11-01 21:21:46'),
(23, 21, 1, 'Plastic Bottle', 10, 50, 'REC-20261103-1003', '2026-11-03 14:18:22'),
(24, 29, 4, 'Cardboard / Paper', 8, 32, 'REC-20261103-6508', '2026-11-03 14:19:34'),
(25, 3, 2, 'Can', 10, 80, 'REC-20261103-2560', '2026-11-03 14:20:21'),
(28, 3, 1, 'Plastic Bottle', 5, 25, 'REC-20261128-4192', '2026-11-28 13:31:49'),
(29, 3, 2, 'Can', 100, 800, 'REC-20261128-3652', '2026-11-28 13:34:18');

INSERT INTO `redemptions` (`id`, `user_id`, `reward_id`, `reward_title`, `points_spent`, `redemption_code`, `status`, `created_at`) VALUES
(1, 5, 24, 'Noodles & Coffee Bundle (3 Noodles + 3 Coffee)', 180, 'RDM-32217', 'received', '2026-11-02 00:10:25'),
(3, 3, 23, 'Eco Tote Bag (Reusable)', 200, 'RDM-19541', 'received', '2026-11-03 14:20:50'),
(13, 3, 24, 'Noodles & Coffee Bundle (3 Noodles + 3 Coffee)', 180, 'RDM-89645', 'received', '2026-11-28 13:34:44');

INSERT INTO `login_attempts` (`id`, `email`, `ip_address`, `success`, `reason`, `created_at`) VALUES
(8, 'sadas@gmail.com', '127.0.0.1', 0, 'unknown_email', '2026-11-19 10:55:51'),
(9, 'sadas@gmail.com', '127.0.0.1', 0, 'unknown_email', '2026-11-19 10:55:56'),
(10, 'sadas@gmail.com', '127.0.0.1', 0, 'unknown_email', '2026-11-19 10:55:58'),
(11, 'sadas@gmail.com', '127.0.0.1', 0, 'unknown_email', '2026-11-19 10:56:00'),
(12, 'sadas@gmail.com', '127.0.0.1', 0, 'unknown_email', '2026-11-19 10:56:02'),
(15, 'noel@example.com', '127.0.0.1', 0, 'wrong_password', '2026-11-19 10:56:21'),
(26, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-19 11:01:49'),
(27, 'maria@example.com', '127.0.0.1', 0, 'wrong_password', '2026-11-19 11:02:00'),
(28, 'maria@example.com', '127.0.0.1', 0, 'wrong_password', '2026-11-19 11:02:04'),
(29, 'maria@example.com', '127.0.0.1', 0, 'wrong_password', '2026-11-19 11:02:14'),
(30, 'maria@example.com', '127.0.0.1', 0, 'wrong_password', '2026-11-19 11:02:17'),
(31, 'maria@example.com', '127.0.0.1', 0, 'lockout_triggered', '2026-11-19 11:02:20'),
(32, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-19 11:02:28'),
(33, 'maria@example.com', '127.0.0.1', 0, 'account_locked', '2026-11-19 11:04:18'),
(34, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-19 11:10:00'),
(35, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-20 23:31:16'),
(36, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-20 23:34:37'),
(37, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-20 23:36:08'),
(38, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-20 23:36:26'),
(39, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-20 23:36:41'),
(40, 'admin@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-20 23:37:56'),
(41, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-21 07:24:41'),
(42, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-21 07:24:50'),
(43, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-21 08:10:40'),
(44, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-21 08:23:09'),
(45, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-21 08:23:16'),
(46, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-22 07:17:22'),
(47, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 10:20:24'),
(48, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-23 10:21:17'),
(49, 'admin@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-23 10:21:36'),
(50, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 11:27:32'),
(51, 'face-login', '127.0.0.1', 0, 'face_not_matched', '2026-11-23 14:35:41'),
(53, 'noel@example.com', '127.0.0.1', 1, 'face_login_ok', '2026-11-23 14:37:33'),
(54, 'face-login', '127.0.0.1', 0, 'face_not_matched', '2026-11-23 14:38:15'),
(55, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 14:44:55'),
(56, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 14:57:12'),
(57, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 15:27:53'),
(59, 'maligayaanniecriselle@gmail.com', '127.0.0.1', 1, 'google_signup', '2026-11-23 16:04:54'),
(60, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 16:10:27'),
(61, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-23 16:10:36'),
(62, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 16:26:40'),
(63, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 16:28:04'),
(64, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 16:46:53'),
(65, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 17:38:02'),
(66, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-23 18:10:40'),
(67, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-24 07:27:54'),
(68, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-24 07:28:34'),
(69, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-24 07:47:11'),
(70, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-24 07:49:08'),
(71, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-24 07:49:22'),
(72, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-24 08:03:17'),
(73, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-24 08:27:28'),
(74, 'admin@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-24 08:36:46'),
(75, 'face-login', '127.0.0.1', 0, 'face_not_matched', '2026-11-25 22:18:16'),
(76, 'noel@example.com', '127.0.0.1', 1, 'face_login_ok', '2026-11-25 22:18:56'),
(77, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-25 22:19:08'),
(78, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-25 22:33:15'),
(79, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-25 22:33:54'),
(80, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-26 04:37:30'),
(81, 'admin@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-26 04:38:29'),
(82, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-26 04:38:56'),
(83, 'admin@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-26 04:40:52'),
(86, 'maligayaanniecriselle@gmail.com', '127.0.0.1', 1, 'google_login', '2026-11-27 15:42:52'),
(87, 'maligayaanniecriselle@gmail.com', '127.0.0.1', 1, 'google_login', '2026-11-27 15:43:54'),
(88, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-27 15:44:38'),
(89, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-27 15:51:12'),
(90, 'maligayaanniecriselle@gmail.com', '127.0.0.1', 1, 'google_login', '2026-11-27 15:54:58'),
(91, 'admin@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-27 15:55:22'),
(92, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-27 16:03:01'),
(93, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-27 22:52:10'),
(95, 'fadriquelannoel@gmail.com', '127.0.0.1', 1, 'ok', '2026-11-27 23:05:22'),
(96, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-27 23:13:26'),
(97, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-28 08:21:55'),
(98, 'noel@example.com', '127.0.0.1', 1, 'ok', '2026-11-28 08:26:43'),
(99, 'admin@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-28 08:29:40'),
(100, 'maligayaanniecriselle@gmail.com', '127.0.0.1', 1, 'face_login_ok', '2026-11-28 08:38:48'),
(101, 'face-login', '127.0.0.1', 0, 'face_not_matched', '2026-11-28 08:39:24'),
(102, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-28 08:42:27'),
(103, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-28 08:48:28'),
(104, 'admin@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-28 08:51:16'),
(105, 'face-login', '127.0.0.1', 0, 'face_not_matched', '2026-11-28 08:52:55'),
(106, 'staff@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-28 09:09:55'),
(107, 'fadriquelannoel28@gmail.com', '127.0.0.1', 1, 'google_login', '2026-11-28 09:23:08'),
(108, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-28 09:39:09'),
(109, 'admin@ecocoins.ph', '127.0.0.1', 1, 'ok', '2026-11-28 09:39:24'),
(110, 'face-login', '127.0.0.1', 0, 'face_not_matched', '2026-11-28 13:17:57'),
(111, 'maria@example.com', '127.0.0.1', 1, 'ok', '2026-11-28 13:20:41');

INSERT INTO `contact_messages` (`id`, `user_id`, `resident_name`, `resident_email`, `barangay`, `subject`, `message`, `email_sent`, `created_at`) VALUES
(3, NULL, 'Noel Andrei Lureno Fadriquelan', 'noel@example.com', 'Pinagkawitan', 'Contact Support', 'Support Contact', 1, '2026-11-23 16:47:16');

INSERT INTO `password_reset_codes` (`id`, `user_id`, `email`, `code_hash`, `expires_at`, `attempts`, `used`, `created_at`) VALUES
(2, NULL, 'fadriquelannoel@gmail.com', 'scrypt:32768:8:1$VvxhYLhosDXBdnL8$885ab16787272b007dcc82a654aba3d2de6bd349900e3479fb71c9ce278ad11f20ed3d154dc7c179860cb531f071291cf4beb9229259b961eb722eb551ae2bb5', '2026-11-27 23:19:11', 0, 1, '2026-11-27 23:04:11'),
(3, 47, 'fadriquelannoel28@gmail.com', 'scrypt:32768:8:1$xjvGemi9QquwPozZ$293b768e3e5a80e83a775045a06ea225cf232f1488d76bdc26580d9cde018edc8c23ef9da95795abebc23d442e26009cb5032437d399d7310f7e495820aaec9b', '2026-11-28 09:49:21', 0, 1, '2026-11-28 09:34:21'),
(4, 47, 'fadriquelannoel28@gmail.com', 'scrypt:32768:8:1$dv0d483wazWKPOz9$ffeed695a795432280e63af62a83bbee7e79cffd27d1359dda31b56e1ec41a53abc2e232ce028d3a1966f3d73af5d0397294f347b18a00e536347df9ac9301c6', '2026-11-28 09:49:33', 0, 0, '2026-11-28 09:34:33');

SET FOREIGN_KEY_CHECKS = 1;
