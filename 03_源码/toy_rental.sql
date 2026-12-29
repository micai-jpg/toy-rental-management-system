-- MySQL dump 10.13  Distrib 5.6.5-m8, for Win32 (x86)
--
-- Host: localhost    Database: toy_rental
-- ------------------------------------------------------
-- Server version	5.6.5-m8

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

--
-- Current Database: `toy_rental`
--

-- 说明：以下两行已注释。部署到云数据库时库已由平台创建好，
-- 执行本脚本前请先手动切到目标库，或取消注释后按需修改库名。
-- CREATE DATABASE /*!32312 IF NOT EXISTS*/ `toy_rental` /*!40100 DEFAULT CHARACTER SET utf8mb4 */;
-- USE `toy_rental`;

--
-- Table structure for table `employee`
--

DROP TABLE IF EXISTS `employee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `employee` (
  `emp_id` int(11) NOT NULL AUTO_INCREMENT COMMENT '营业员编号',
  `name` varchar(50) NOT NULL COMMENT '姓名',
  PRIMARY KEY (`emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employee`
--

LOCK TABLES `employee` WRITE;
/*!40000 ALTER TABLE `employee` DISABLE KEYS */;
INSERT INTO `employee` VALUES (1,'张明'),(2,'李红');
/*!40000 ALTER TABLE `employee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventory_check`
--

DROP TABLE IF EXISTS `inventory_check`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_check` (
  `check_id` int(11) NOT NULL AUTO_INCREMENT,
  `toy_id` int(11) NOT NULL,
  `emp_id` int(11) NOT NULL,
  `check_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `result` varchar(50) NOT NULL,
  `note` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`check_id`),
  KEY `toy_id` (`toy_id`),
  KEY `emp_id` (`emp_id`),
  CONSTRAINT `inventory_check_ibfk_1` FOREIGN KEY (`toy_id`) REFERENCES `toy` (`toy_id`),
  CONSTRAINT `inventory_check_ibfk_2` FOREIGN KEY (`emp_id`) REFERENCES `employee` (`emp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventory_check`
--

LOCK TABLES `inventory_check` WRITE;
/*!40000 ALTER TABLE `inventory_check` DISABLE KEYS */;
/*!40000 ALTER TABLE `inventory_check` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `member`
--

DROP TABLE IF EXISTS `member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `member` (
  `member_id` int(11) NOT NULL AUTO_INCREMENT COMMENT '会员号',
  `name` varchar(50) NOT NULL COMMENT '姓名',
  `address` varchar(200) DEFAULT NULL COMMENT '地址',
  `phone` varchar(20) DEFAULT NULL COMMENT '联系电话',
  `join_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入会时间',
  `points` int(11) NOT NULL DEFAULT '10' COMMENT '会员点数',
  `deposit` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT '押金',
  PRIMARY KEY (`member_id`),
  UNIQUE KEY `phone` (`phone`),
  KEY `idx_member_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `member`
--

LOCK TABLES `member` WRITE;
/*!40000 ALTER TABLE `member` DISABLE KEYS */;
INSERT INTO `member` VALUES (1,'王强','海淀区中关村1号','13800138001','2026-11-01 09:00:00',5,100.00),(2,'刘洋','朝阳区建国路2号','13800138002','2026-11-02 10:00:00',4,100.00),(3,'赵敏','西城区复兴门3号','13800138003','2026-11-03 11:00:00',10,200.00),(4,'陈晨','海淀区学院路5号','13900139005','2026-11-19 18:58:13',9,100.00);
/*!40000 ALTER TABLE `member` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rental`
--

DROP TABLE IF EXISTS `rental`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `rental` (
  `rental_id` int(11) NOT NULL AUTO_INCREMENT COMMENT '租借记录号',
  `toy_id` int(11) NOT NULL COMMENT '玩具编号',
  `member_id` int(11) NOT NULL COMMENT '会员号',
  `emp_id` int(11) NOT NULL COMMENT '营业员编号',
  `rent_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '租借日期',
  `return_date` datetime DEFAULT NULL COMMENT '归还日期',
  `points_deducted` int(11) NOT NULL DEFAULT '1' COMMENT '扣除点数',
  `damage_fee` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT '损坏费用',
  `status` enum('出租中','已归还') NOT NULL DEFAULT '出租中' COMMENT '状态',
  PRIMARY KEY (`rental_id`),
  KEY `fk_rental_toy` (`toy_id`),
  KEY `fk_rental_member` (`member_id`),
  KEY `fk_rental_emp` (`emp_id`),
  KEY `idx_rental_rent_date` (`rent_date`),
  CONSTRAINT `fk_rental_emp` FOREIGN KEY (`emp_id`) REFERENCES `employee` (`emp_id`),
  CONSTRAINT `fk_rental_member` FOREIGN KEY (`member_id`) REFERENCES `member` (`member_id`),
  CONSTRAINT `fk_rental_toy` FOREIGN KEY (`toy_id`) REFERENCES `toy` (`toy_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rental`
--

LOCK TABLES `rental` WRITE;
/*!40000 ALTER TABLE `rental` DISABLE KEYS */;
INSERT INTO `rental` VALUES (1,3,2,1,'2026-11-19 17:52:13','2026-11-19 19:21:06',1,0.00,'已归还'),(2,1,1,2,'2026-11-19 18:02:11','2026-11-19 21:56:19',1,0.00,'已归还'),(3,5,4,1,'2026-11-19 19:05:22','2026-11-19 21:59:35',1,0.00,'已归还'),(4,2,1,1,'2026-11-19 21:55:14','2026-11-19 21:59:53',1,0.00,'已归还'),(5,1,1,1,'2026-11-19 21:56:26',NULL,1,0.00,'出租中'),(6,5,1,1,'2026-11-19 21:59:41',NULL,1,0.00,'出租中'),(7,3,1,1,'2026-11-19 21:59:42',NULL,1,0.00,'出租中');
/*!40000 ALTER TABLE `rental` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shift`
--

DROP TABLE IF EXISTS `shift`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `shift` (
  `shift_id` int(11) NOT NULL AUTO_INCREMENT,
  `emp_id` int(11) NOT NULL,
  `start_time` datetime NOT NULL,
  `end_time` datetime NOT NULL,
  `rental_count` int(11) NOT NULL DEFAULT '0',
  `return_count` int(11) NOT NULL DEFAULT '0',
  `damage_fee_total` decimal(10,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`shift_id`),
  KEY `emp_id` (`emp_id`),
  CONSTRAINT `shift_ibfk_1` FOREIGN KEY (`emp_id`) REFERENCES `employee` (`emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shift`
--

LOCK TABLES `shift` WRITE;
/*!40000 ALTER TABLE `shift` DISABLE KEYS */;
INSERT INTO `shift` VALUES (1,1,'2026-11-19 00:00:00','2026-11-19 23:59:59',6,3,0.00),(2,2,'2026-11-19 00:00:00','2026-11-19 23:59:59',1,1,0.00);
/*!40000 ALTER TABLE `shift` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `toy`
--

DROP TABLE IF EXISTS `toy`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `toy` (
  `toy_id` int(11) NOT NULL AUTO_INCREMENT COMMENT '玩具编号',
  `purchase_date` date NOT NULL COMMENT '进货日期',
  `price` decimal(10,2) NOT NULL COMMENT '价格',
  `attachment_count` int(11) NOT NULL DEFAULT '0' COMMENT '附件数量',
  `damage_status` varchar(100) NOT NULL DEFAULT '完好' COMMENT '损坏情况',
  `is_scrapped` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否报废',
  `status` enum('在库','出租','维修','报废') NOT NULL DEFAULT '在库' COMMENT '状态',
  PRIMARY KEY (`toy_id`),
  KEY `idx_toy_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `toy`
--

LOCK TABLES `toy` WRITE;
/*!40000 ALTER TABLE `toy` DISABLE KEYS */;
INSERT INTO `toy` VALUES (1,'2026-01-10',80.00,5,'完好',0,'出租'),(2,'2026-02-15',120.00,8,'完好',0,'在库'),(3,'2026-03-20',60.00,3,'轻微划痕',0,'出租'),(4,'2025-12-05',45.00,2,'完好',1,'报废'),(5,'2026-11-19',99.00,4,'完好',0,'出租');
/*!40000 ALTER TABLE `toy` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary table structure for view `v_current_rental`
--

DROP TABLE IF EXISTS `v_current_rental`;
/*!50001 DROP VIEW IF EXISTS `v_current_rental`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE TABLE `v_current_rental` (
  `rental_id` int(11),
  `member_name` varchar(50),
  `toy_id` int(11),
  `rent_date` datetime,
  `damage_fee` decimal(10,2)
) ENGINE=MyISAM */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `v_toy_status`
--

DROP TABLE IF EXISTS `v_toy_status`;
/*!50001 DROP VIEW IF EXISTS `v_toy_status`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE TABLE `v_toy_status` (
  `toy_id` int(11),
  `status` enum('在库','出租','维修','报废'),
  `damage_status` varchar(100),
  `is_scrapped` tinyint(1),
  `rent_times` bigint(21)
) ENGINE=MyISAM */;
SET character_set_client = @saved_cs_client;

--
-- Dumping routines for database 'toy_rental'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_rent_toy` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50020 DEFINER=``@`localhost`*/ /*!50003 PROCEDURE `sp_rent_toy`(
  IN p_member_id INT,
  IN p_toy_id    INT,
  IN p_emp_id    INT
)
BEGIN
  DECLARE v_points INT;
  DECLARE v_status VARCHAR(10);
  DECLARE v_scrapped TINYINT;

  START TRANSACTION;

  SELECT points INTO v_points FROM member WHERE member_id = p_member_id FOR UPDATE;
  SELECT status, is_scrapped INTO v_status, v_scrapped FROM toy WHERE toy_id = p_toy_id FOR UPDATE;

  IF v_points IS NULL THEN
    ROLLBACK; SELECT '失败：会员不存在' AS msg;
  ELSEIF v_points < 1 THEN
    ROLLBACK; SELECT '失败：会员点数不足' AS msg;
  ELSEIF v_status <> '在库' OR v_scrapped = 1 THEN
    ROLLBACK; SELECT '失败：玩具不可出租' AS msg;
  ELSE
    INSERT INTO rental(toy_id, member_id, emp_id, rent_date, points_deducted, damage_fee, status)
    VALUES (p_toy_id, p_member_id, p_emp_id, NOW(), 1, 0.00, '出租中');
    UPDATE toy SET status = '出租' WHERE toy_id = p_toy_id;
    UPDATE member SET points = points - 1 WHERE member_id = p_member_id;
    UPDATE shift SET rental_count = rental_count + 1
     WHERE emp_id = p_emp_id AND NOW() BETWEEN start_time AND end_time;
    COMMIT;
    SELECT '成功：出租完成，扣1点' AS msg;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_return_toy` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50020 DEFINER=``@`localhost`*/ /*!50003 PROCEDURE `sp_return_toy`(
  IN p_rental_id INT,
  IN p_damage_fee DECIMAL(10,2)
)
BEGIN
  DECLARE v_toy_id INT;
  DECLARE v_returned DATETIME;

  START TRANSACTION;

  SELECT toy_id, return_date INTO v_toy_id, v_returned
  FROM rental WHERE rental_id = p_rental_id FOR UPDATE;

  IF v_toy_id IS NULL THEN
    ROLLBACK; SELECT '失败：租借记录不存在' AS msg;
  ELSEIF v_returned IS NOT NULL THEN
    ROLLBACK; SELECT '失败：该记录已归还' AS msg;
  ELSE
    UPDATE rental
       SET return_date = NOW(), damage_fee = p_damage_fee, status = '已归还'
     WHERE rental_id = p_rental_id;
    IF p_damage_fee > 0 THEN
      UPDATE toy SET status = '维修', damage_status = '损坏待修' WHERE toy_id = v_toy_id;
    ELSE
      UPDATE toy SET status = '在库' WHERE toy_id = v_toy_id;
    END IF;
    UPDATE shift SET return_count = return_count + 1,
                     damage_fee_total = damage_fee_total + p_damage_fee
     WHERE emp_id = (SELECT emp_id FROM rental WHERE rental_id = p_rental_id)
       AND NOW() BETWEEN start_time AND end_time;
    COMMIT;
    SELECT '成功：归还完成' AS msg;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `toy_rental`
--

USE `toy_rental`;

--
-- Final view structure for view `v_current_rental`
--

/*!50001 DROP TABLE IF EXISTS `v_current_rental`*/;
/*!50001 DROP VIEW IF EXISTS `v_current_rental`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=``@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_current_rental` AS select `r`.`rental_id` AS `rental_id`,`m`.`name` AS `member_name`,`t`.`toy_id` AS `toy_id`,`r`.`rent_date` AS `rent_date`,`r`.`damage_fee` AS `damage_fee` from ((`rental` `r` join `member` `m` on((`r`.`member_id` = `m`.`member_id`))) join `toy` `t` on((`r`.`toy_id` = `t`.`toy_id`))) where isnull(`r`.`return_date`) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_toy_status`
--

/*!50001 DROP TABLE IF EXISTS `v_toy_status`*/;
/*!50001 DROP VIEW IF EXISTS `v_toy_status`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=``@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_toy_status` AS select `t`.`toy_id` AS `toy_id`,`t`.`status` AS `status`,`t`.`damage_status` AS `damage_status`,`t`.`is_scrapped` AS `is_scrapped`,count(`r`.`rental_id`) AS `rent_times` from (`toy` `t` left join `rental` `r` on((`t`.`toy_id` = `r`.`toy_id`))) group by `t`.`toy_id`,`t`.`status`,`t`.`damage_status`,`t`.`is_scrapped` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-23 13:40:37
