CREATE DATABASE IF NOT EXISTS museum_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE museum_management;
SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS ARTIFACT_REPAIR, INSPECTION_ASSIGNMENT, EXHIBITION_HANDLING_ASSIGNMENT, SUBMISSION_HANDLING_ASSIGNMENT, EXHIBITION_ARTIFACT, ARTIFACT_MOVEMENT, SUBMISSION_DECISION, SUBMISSION_PHOTO, PUBLIC_SUBMISSION, ARTIFACT, EXHIBITION, LOCATION, ARTIFACT_CATEGORY, OWNER_LOGIN, PUBLIC_USER, STAFF;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE STAFF (
 staff_id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(120) NOT NULL, email VARCHAR(180) NOT NULL UNIQUE,
 phone VARCHAR(30), password_hash VARCHAR(255) NOT NULL, joining_date DATE NOT NULL,
 employment_status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active', must_change_password BOOLEAN NOT NULL DEFAULT FALSE, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
CREATE TABLE OWNER_LOGIN (
 owner_id INT AUTO_INCREMENT PRIMARY KEY, staff_id INT NOT NULL UNIQUE, email VARCHAR(180) NOT NULL UNIQUE,
 password_hash VARCHAR(255) NOT NULL, account_status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
 FOREIGN KEY(staff_id) REFERENCES STAFF(staff_id)
) ENGINE=InnoDB;
CREATE TABLE PUBLIC_USER (
 user_id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(120) NOT NULL, email VARCHAR(180) NOT NULL UNIQUE,
 phone VARCHAR(30), password_hash VARCHAR(255) NOT NULL, account_status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
CREATE TABLE ARTIFACT_CATEGORY (category_id INT AUTO_INCREMENT PRIMARY KEY, category_name VARCHAR(100) NOT NULL UNIQUE) ENGINE=InnoDB;
CREATE TABLE LOCATION (location_id INT AUTO_INCREMENT PRIMARY KEY, location_name VARCHAR(150) NOT NULL UNIQUE) ENGINE=InnoDB;
CREATE TABLE PUBLIC_SUBMISSION (
 submission_id INT AUTO_INCREMENT PRIMARY KEY, user_id INT NOT NULL, submitter_name VARCHAR(120) NOT NULL,
 submitter_email VARCHAR(180) NOT NULL, submitter_phone VARCHAR(30), artifact_name VARCHAR(180) NOT NULL,
 description TEXT NOT NULL, discovery_location VARCHAR(255) NOT NULL, discovery_date DATE,
 submitted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 current_status ENUM('Pending','Assigned','Under Review','Approved','Rejected','Awaiting Receipt','Registered') NOT NULL DEFAULT 'Pending',
 FOREIGN KEY(user_id) REFERENCES PUBLIC_USER(user_id)
) ENGINE=InnoDB;
CREATE TABLE SUBMISSION_PHOTO (
 photo_id INT AUTO_INCREMENT PRIMARY KEY, submission_id INT NOT NULL, file_path VARCHAR(255) NOT NULL,
 uploaded_at DATETIME DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY(submission_id) REFERENCES PUBLIC_SUBMISSION(submission_id) ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE SUBMISSION_DECISION (
 decision_id INT AUTO_INCREMENT PRIMARY KEY, submission_id INT NOT NULL, decided_by INT NOT NULL,
 decision ENUM('Approved','Rejected') NOT NULL, reason TEXT NOT NULL, decision_date DATETIME DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(submission_id) REFERENCES PUBLIC_SUBMISSION(submission_id), FOREIGN KEY(decided_by) REFERENCES STAFF(staff_id)
) ENGINE=InnoDB;
CREATE TABLE ARTIFACT (
 artifact_id INT AUTO_INCREMENT PRIMARY KEY, category_id INT NOT NULL, current_location_id INT NOT NULL,
 artifact_name VARCHAR(180) NOT NULL, description TEXT NOT NULL, material VARCHAR(120), historical_period VARCHAR(120),
 received_at DATE, status ENUM('In Storage','On Display','Under Inspection','Under Repair','In Transit') NOT NULL DEFAULT 'In Storage',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY(category_id) REFERENCES ARTIFACT_CATEGORY(category_id),
 FOREIGN KEY(current_location_id) REFERENCES LOCATION(location_id)
) ENGINE=InnoDB;
CREATE TABLE EXHIBITION (
 exhibition_id INT AUTO_INCREMENT PRIMARY KEY, venue_location_id INT NULL, exhibition_name VARCHAR(180) NOT NULL,
 description TEXT NOT NULL, venue_name VARCHAR(180) NOT NULL, venue_address VARCHAR(255) NOT NULL,
 start_datetime DATETIME NOT NULL, end_datetime DATETIME NOT NULL, opening_time TIME NOT NULL, closing_time TIME NOT NULL,
 status ENUM('Planned','Ongoing','Completed','Cancelled') NOT NULL DEFAULT 'Planned',
 FOREIGN KEY(venue_location_id) REFERENCES LOCATION(location_id), CHECK(end_datetime > start_datetime)
) ENGINE=InnoDB;
CREATE TABLE EXHIBITION_ARTIFACT (
 exhibition_artifact_id INT AUTO_INCREMENT PRIMARY KEY, exhibition_id INT NOT NULL, artifact_id INT NOT NULL,
 display_start DATETIME NOT NULL, display_end DATETIME NOT NULL,
 display_status ENUM('Planned','On Display','Returned','Cancelled') NOT NULL DEFAULT 'Planned', original_location_id INT NULL,
 FOREIGN KEY(original_location_id) REFERENCES LOCATION(location_id), FOREIGN KEY(exhibition_id) REFERENCES EXHIBITION(exhibition_id) ON DELETE CASCADE,
 FOREIGN KEY(artifact_id) REFERENCES ARTIFACT(artifact_id), CHECK(display_end > display_start),
 UNIQUE KEY uq_exhibition_artifact_period (exhibition_id,artifact_id,display_start)
) ENGINE=InnoDB;
CREATE TABLE SUBMISSION_HANDLING_ASSIGNMENT (
 submission_assignment_id INT AUTO_INCREMENT PRIMARY KEY, submission_id INT NOT NULL, staff_id INT NOT NULL,
 assigned_by_owner_id INT NOT NULL, instructions TEXT, assigned_at DATETIME DEFAULT CURRENT_TIMESTAMP, due_date DATE NOT NULL,
 status ENUM('Assigned','In Progress','Completed','Cancelled') NOT NULL DEFAULT 'Assigned', completion_remarks TEXT, completed_at DATETIME NULL,
 FOREIGN KEY(submission_id) REFERENCES PUBLIC_SUBMISSION(submission_id), FOREIGN KEY(staff_id) REFERENCES STAFF(staff_id),
 FOREIGN KEY(assigned_by_owner_id) REFERENCES OWNER_LOGIN(owner_id)
) ENGINE=InnoDB;
CREATE TABLE EXHIBITION_HANDLING_ASSIGNMENT (
 exhibition_assignment_id INT AUTO_INCREMENT PRIMARY KEY, exhibition_id INT NOT NULL, staff_id INT NOT NULL,
 assigned_by_owner_id INT NOT NULL, instructions TEXT, assigned_at DATETIME DEFAULT CURRENT_TIMESTAMP, due_date DATE NOT NULL,
 status ENUM('Assigned','In Progress','Completed','Cancelled') NOT NULL DEFAULT 'Assigned', completion_remarks TEXT, completed_at DATETIME NULL,
 FOREIGN KEY(exhibition_id) REFERENCES EXHIBITION(exhibition_id), FOREIGN KEY(staff_id) REFERENCES STAFF(staff_id),
 FOREIGN KEY(assigned_by_owner_id) REFERENCES OWNER_LOGIN(owner_id)
) ENGINE=InnoDB;
CREATE TABLE INSPECTION_ASSIGNMENT (
 inspection_assignment_id INT AUTO_INCREMENT PRIMARY KEY, artifact_id INT NOT NULL, repair_staff_id INT NOT NULL,
 assigned_by_owner_id INT NOT NULL, inspection_location_id INT NOT NULL, problem_description TEXT NOT NULL,
 instructions TEXT, assigned_at DATETIME DEFAULT CURRENT_TIMESTAMP, due_date DATE NOT NULL,
 status ENUM('Assigned','In Progress','Completed','Cancelled') NOT NULL DEFAULT 'Assigned', completion_remarks TEXT,
 completed_at DATETIME NULL, original_location_id INT NOT NULL,
 FOREIGN KEY(artifact_id) REFERENCES ARTIFACT(artifact_id), FOREIGN KEY(repair_staff_id) REFERENCES STAFF(staff_id),
 FOREIGN KEY(assigned_by_owner_id) REFERENCES OWNER_LOGIN(owner_id), FOREIGN KEY(inspection_location_id) REFERENCES LOCATION(location_id),
 FOREIGN KEY(original_location_id) REFERENCES LOCATION(location_id)
) ENGINE=InnoDB;
CREATE TABLE ARTIFACT_MOVEMENT (
 movement_id INT AUTO_INCREMENT PRIMARY KEY, artifact_id INT NOT NULL, from_location_id INT NOT NULL, to_location_id INT NOT NULL,
 moved_by INT NOT NULL, movement_date DATETIME DEFAULT CURRENT_TIMESTAMP, reason VARCHAR(255) NOT NULL,
 FOREIGN KEY(artifact_id) REFERENCES ARTIFACT(artifact_id), FOREIGN KEY(from_location_id) REFERENCES LOCATION(location_id),
 FOREIGN KEY(to_location_id) REFERENCES LOCATION(location_id), FOREIGN KEY(moved_by) REFERENCES STAFF(staff_id),
 UNIQUE KEY uq_movement_reason_artifact (artifact_id,reason)
) ENGINE=InnoDB;
CREATE TABLE ARTIFACT_REPAIR (
 repair_id INT AUTO_INCREMENT PRIMARY KEY, inspection_assignment_id INT NOT NULL UNIQUE, observed_condition TEXT NOT NULL,
 damage_details TEXT, repair_required BOOLEAN NOT NULL DEFAULT FALSE, repair_method TEXT, repair_cost DECIMAL(10,2),
 started_at DATETIME NULL, completed_at DATETIME NOT NULL, status ENUM('No Repair Required','Repair Completed','Repair Pending') NOT NULL,
 completion_remarks TEXT, FOREIGN KEY(inspection_assignment_id) REFERENCES INSPECTION_ASSIGNMENT(inspection_assignment_id)
) ENGINE=InnoDB;

INSERT INTO ARTIFACT_CATEGORY(category_name) VALUES ('Sculpture'),('Painting'),('Ceramic'),('Manuscript'),('Coin'),('Textile'),('Archaeological Object');
INSERT INTO LOCATION(location_name) VALUES ('Main Storage'),('Conservation Lab'),('Exhibition Hall A'),('Exhibition Hall B');
