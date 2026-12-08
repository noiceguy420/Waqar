-- waqardb.client definition

CREATE TABLE `client` (
                          `id` int NOT NULL AUTO_INCREMENT,
                          `email` varchar(70) NOT NULL,
                          `Username` varchar(30) NOT NULL,
                          `Pass_hash` varchar(65) NOT NULL,
                          `phone_number` varchar(15) NOT NULL COMMENT 'the clients phone number',
                          PRIMARY KEY (`id`),
                          UNIQUE KEY `client_pk_2` (`email`),
                          UNIQUE KEY `Username` (`Username`),
                          CONSTRAINT `noEmailSymbol` CHECK ((locate(_utf8mb4'@',`Username`) = 0))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- waqardb.contract definition

CREATE TABLE `contract` (
                            `id` binary(16) NOT NULL DEFAULT (uuid_to_bin(uuid())) COMMENT 'contract id',
                            PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- waqardb.employee definition

CREATE TABLE `employee` (
                            `id` varchar(10) NOT NULL COMMENT 'employees nat. id used as pk',
                            `name` varchar(100) NOT NULL COMMENT 'employee name as in nat. id',
                            `gender` enum('male','female') NOT NULL COMMENT '0 = female, 1 = male',
                            `phone_number_1` varchar(9) NOT NULL COMMENT 'first phone number mandatory',
                            `phone_number_2` varchar(9) DEFAULT NULL COMMENT 'just in case 2nd phone number',
                            `job_desc` varchar(150) NOT NULL COMMENT 'describes employees job',
                            `spec` varchar(150) DEFAULT 'not medical' COMMENT 'employee (medical)specialty',
                            `years_of_exp` tinyint NOT NULL DEFAULT '0' COMMENT 'years of exp of the employee',
                            PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- waqardb.locations definition

CREATE TABLE `locations` (
                             `id` binary(16) NOT NULL DEFAULT (uuid_to_bin(uuid())) COMMENT 'location id',
                             `longitude` decimal(9,6) NOT NULL,
                             `latitude` decimal(9,6) NOT NULL,
                             PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- waqardb.client_session definition

CREATE TABLE `client_session` (
                                  `id` int NOT NULL AUTO_INCREMENT COMMENT 'table id',
                                  `token_hash` binary(32) NOT NULL COMMENT 'refresh token hash',
                                  `client_id` int NOT NULL COMMENT 'client that logged in',
                                  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'date of creation, date of expiry computed from this',
                                  `active` tinyint(1) DEFAULT '1' COMMENT 'for the upcomming constraint, NOTE: set inactive to null not false, used also to prevent accidental expiry extensions',
                                  PRIMARY KEY (`id`),
                                  UNIQUE KEY `token_hash` (`token_hash`),
                                  UNIQUE KEY `only_one_active_client` (`client_id`,`active`) COMMENT 'ony one active client session allowed',
                                  CONSTRAINT `client_session_frk` FOREIGN KEY (`client_id`) REFERENCES `client` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
                                  CONSTRAINT `active_true_or_null` CHECK (((`active` is null) or (`active` = true)))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- waqardb.patient definition

CREATE TABLE `patient` (
                           `id` int NOT NULL AUTO_INCREMENT,
                           `Name` varchar(100) NOT NULL COMMENT 'what would he like t be called',
                           `date_of_birth` date NOT NULL COMMENT 'get age from here',
                           `gender` enum('MALE','FEMALE') NOT NULL COMMENT 'enum to represent the patients gender',
                           `phone_number` varchar(15) NOT NULL COMMENT 'should contain phone number of the patient not client but wont be enforced',
                           `chronic_diseases` set('Hyperlipidemia','Obesity','Hypertension','Metabolic syndrome','Type 2 Diabetes mellitus','Chronic low back pain syndromes','Osteoarthritis','Bronchial asthma','Ischemic heart disease','Atherosclerosis','Rheumatoid arthritis','Gout','Hypothyroidism','Chronic kidney disease','Chronic Obstructive Pulmonary Disease','Heart failure','Cerebrovascular disease','Deep vein thrombosis','Peripheral artery disease','Chronic bronchitis','Osteoporosis','Type 1 Diabetes mellitus','Hyperthyroidism','Emphysema','Interstitial lung disease','Rheumatic heart disease','Bronchiectasis','Breast cancer','Colorectal cancer','Lung cancer','Lymphoma','none') NOT NULL DEFAULT 'none' COMMENT 'a set containing all possible chronic diseases NOTE: PLEASE FILL OUT ALL POSSIBLE VALUES N SET do not LEAVE EMPTY',
                           `client` int NOT NULL COMMENT 'client associated with patient',
                           PRIMARY KEY (`id`),
                           KEY `patient_client_id_fk` (`client`),
                           CONSTRAINT `patient_client_id_fk` FOREIGN KEY (`client`) REFERENCES `client` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- waqardb.patient_locations definition

CREATE TABLE `patient_locations` (
                                     `patient_id` int NOT NULL COMMENT 'patient id',
                                     `location_id` binary(16) NOT NULL COMMENT 'location id',
                                     PRIMARY KEY (`patient_id`,`location_id`),
                                     KEY `location_patient_frk` (`location_id`),
                                     CONSTRAINT `location_patient_frk` FOREIGN KEY (`location_id`) REFERENCES `locations` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
                                     CONSTRAINT `patient_location_frk` FOREIGN KEY (`patient_id`) REFERENCES `patient` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- waqardb.appointment definition

CREATE TABLE `appointment` (
                               `id` binary(16) NOT NULL DEFAULT (uuid_to_bin(uuid())) COMMENT 'appointment id',
                               `patient_id` int NOT NULL COMMENT 'patient id',
                               `dateTime` datetime NOT NULL COMMENT 'appointments date and time',
                               `complaint` varchar(300) NOT NULL COMMENT 'what does the patient complain from',
                               `needs_a_doctor` tinyint(1) NOT NULL COMMENT 'does this patient with this complaint need a doctor',
                               `went_to_a_doctor` tinyint(1) NOT NULL COMMENT 'did the patient already see a doctor for this complaint',
                               `status` enum('PENDING','ACCEPTED','ACTIVE','RESOLVED','REJECTED','CANCELED') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'PENDING' COMMENT 'status of the appointment.',
                               `location` binary(16) NOT NULL COMMENT 'locations where the appointment is to happen',
                               PRIMARY KEY (`id`),
                               UNIQUE KEY `patient_date_unique_key` (`patient_id`,`dateTime`),
                               KEY `appointment_location_frk` (`location`),
                               CONSTRAINT `appointment_location_frk` FOREIGN KEY (`location`) REFERENCES `locations` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
                               CONSTRAINT `appointment_patient_id_fk` FOREIGN KEY (`patient_id`) REFERENCES `patient` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- waqardb.appointment_employee definition

CREATE TABLE `appointment_employee` (
                                        `employee_id` varchar(10) NOT NULL,
                                        `appointment_id` binary(16) NOT NULL,
                                        PRIMARY KEY (`employee_id`,`appointment_id`),
                                        UNIQUE KEY `employee_id` (`employee_id`,`appointment_id`),
                                        KEY `appointment_frk` (`appointment_id`),
                                        CONSTRAINT `appointment_frk` FOREIGN KEY (`appointment_id`) REFERENCES `appointment` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
                                        CONSTRAINT `employee_frk` FOREIGN KEY (`employee_id`) REFERENCES `employee` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- waqardb.post_appointment_case_documentation definition

CREATE TABLE `post_appointment_case_documentation` (
                                                       `Doc_Id` binary(16) NOT NULL DEFAULT (uuid_to_bin(uuid())) COMMENT 'document id',
                                                       `associated_appointment` binary(16) DEFAULT NULL COMMENT 'appointment for this case doc',
                                                       `complaint` varchar(500) NOT NULL COMMENT 'complaint at the time of filing',
                                                       `form_submission_time` datetime NOT NULL COMMENT 'form submission time',
                                                       `vital_signs` json NOT NULL COMMENT 'patient vital signs',
                                                       `input` float NOT NULL COMMENT 'liquid (water) input of patient',
                                                       `output` float NOT NULL COMMENT 'liquid output of the patient',
                                                       `procedures` varchar(200) NOT NULL COMMENT 'procedures done since last submission',
                                                       `Drugs` json NOT NULL COMMENT 'drugs taken since last submission',
                                                       `Doctor_Note` varchar(400) DEFAULT NULL COMMENT 'Doctor note if needed or provided',
                                                       PRIMARY KEY (`Doc_Id`),
                                                       KEY `post_appointment_case_documentation_appointment_id_fk` (`associated_appointment`),
                                                       CONSTRAINT `post_appointment_case_documentation_appointment_id_fk` FOREIGN KEY (`associated_appointment`) REFERENCES `appointment` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;