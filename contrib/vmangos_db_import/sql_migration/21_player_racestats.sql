-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: world
-- ------------------------------------------------------
-- Server version	8.0.46-0ubuntu0.22.04.3

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `player_racestats`
--

DROP TABLE IF EXISTS `player_racestats`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `player_racestats` (
  `race` tinyint unsigned NOT NULL,
  `str` smallint NOT NULL COMMENT 'strength',
  `agi` smallint NOT NULL COMMENT 'agility',
  `sta` smallint NOT NULL COMMENT 'stamina',
  `inte` smallint NOT NULL COMMENT 'intellect',
  `spi` smallint NOT NULL DEFAULT '0' COMMENT 'spirit',
  PRIMARY KEY (`race`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Stores race stats.';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `player_racestats`
--

LOCK TABLES `player_racestats` WRITE;
/*!40000 ALTER TABLE `player_racestats` DISABLE KEYS */;
INSERT INTO `player_racestats` VALUES (1,0,0,0,0,0),(2,3,-3,1,-1,0),(3,2,-2,1,-1,0),(4,-2,2,0,0,0),(5,2,-1,1,-2,0),(6,2,-2,2,-2,0),(7,-3,1,-1,3,0),(8,1,2,0,-3,0),(9,-3,1,-1,3,0),(10,-3,1,0,2,0),(11,1,-3,2,0,0),(22,2,1,0,-3,0),(24,0,-2,2,0,0),(25,0,-2,2,0,0),(26,0,-2,2,0,0),(27,-2,1,-1,2,0),(28,1,-2,2,-1,0),(29,-3,1,0,2,0),(30,0,-1,1,0,0),(31,1,2,0,-3,0),(32,1,-2,2,-1,0),(34,2,-2,1,-1,0),(35,-3,3,-1,1,0),(36,3,-3,1,-1,0),(37,-2,1,-1,2,0);
/*!40000 ALTER TABLE `player_racestats` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-06-28  3:35:16
