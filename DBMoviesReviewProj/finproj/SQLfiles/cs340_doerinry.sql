-- phpMyAdmin SQL Dump
-- version 5.2.1-1.el7.remi
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Jun 09, 2024 at 04:10 PM
-- Server version: 10.6.17-MariaDB-log
-- PHP Version: 8.2.17

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `cs340_doerinry`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`cs340_doerinry`@`%` PROCEDURE `delete_movie` (IN `movieId` INT)   BEGIN
    DELETE FROM Reviews WHERE movie_id = movieId;
    DELETE FROM Ratings WHERE movie_id = movieId;
    DELETE FROM Review_History WHERE movie_id = movieId;
    DELETE FROM Movies WHERE movie_id = movieId;
END$$

--
-- Functions
--
CREATE DEFINER=`cs340_doerinry`@`%` FUNCTION `get_average_rating` (`movieId` INT) RETURNS DECIMAL(3,2) DETERMINISTIC BEGIN
    DECLARE avg_rating DECIMAL(3,2);
    SELECT AVG(rating_value) INTO avg_rating 
    FROM Ratings 
    WHERE movie_id = movieId;
    RETURN avg_rating;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `Movies`
--

CREATE TABLE `Movies` (
  `movie_id` int(11) NOT NULL,
  `title` varchar(100) NOT NULL,
  `director` varchar(100) DEFAULT NULL,
  `genre` varchar(50) DEFAULT NULL,
  `release_date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

--
-- Dumping data for table `Movies`
--

INSERT INTO `Movies` (`movie_id`, `title`, `director`, `genre`, `release_date`) VALUES
(1, 'Dune: Part Two', 'Denis Villeneuve', 'Action, Adventure, Sci-Fi', '2024-03-15'),
(2, 'Kung Fu Panda 4', 'Mike Mitchell, Stephanie Stine', 'Animation, Action, Adventure', '2024-06-07'),
(3, 'Godzilla x Kong: The New Empire', 'Adam Wingard', 'Action, Adventure, Sci-Fi', '2024-05-12'),
(4, 'Bob Marley: One Love', 'Reinaldo Marcus Green', 'Biography, Drama, Music', '2024-02-09'),
(5, 'The Beekeeper', 'David Ayer', 'Action, Thriller', '2024-04-19'),
(6, 'Ghostbusters: Frozen Empire', 'Gil Kenan', 'Adventure, Comedy, Fantasy', '2024-03-29'),
(7, 'Mean Girls', 'Samantha Jayne, Arturo Perez Jr.', 'Comedy, Drama, Musical', '2024-01-17'),
(8, 'Madame Web', 'S.J. Clarkson', 'Action, Adventure, Drama', '2024-10-04'),
(9, 'Night Swim', 'Bryce McGuire', 'Horror, Thriller', '2024-01-26'),
(10, 'Ordinary Angels', 'Jon Gunn', 'Drama', '2024-04-12');

-- --------------------------------------------------------

--
-- Table structure for table `Ratings`
--

CREATE TABLE `Ratings` (
  `user_id` int(11) DEFAULT NULL,
  `movie_id` int(11) DEFAULT NULL,
  `rating_value` int(11) DEFAULT NULL CHECK (`rating_value` between 1 and 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

--
-- Dumping data for table `Ratings`
--

INSERT INTO `Ratings` (`user_id`, `movie_id`, `rating_value`) VALUES
(17, 1, 5),
(17, 8, 2),
(17, 8, 1),
(17, 1, 5),
(17, 2, 4),
(17, 2, 3),
(18, 2, 5),
(18, 1, 5);

--
-- Triggers `Ratings`
--
DELIMITER $$
CREATE TRIGGER `after_rating_insert` AFTER INSERT ON `Ratings` FOR EACH ROW BEGIN
  DELETE FROM Watchlist 
  WHERE user_id = NEW.user_id AND movie_id = NEW.movie_id;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `Reviews`
--

CREATE TABLE `Reviews` (
  `review_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `movie_id` int(11) DEFAULT NULL,
  `rating` int(11) DEFAULT NULL CHECK (`rating` between 1 and 5),
  `review_text` text DEFAULT NULL,
  `review_date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

--
-- Dumping data for table `Reviews`
--

INSERT INTO `Reviews` (`review_id`, `user_id`, `movie_id`, `rating`, `review_text`, `review_date`) VALUES
(32, 17, 1, 5, 'Best movie I\'ve seen all year', '2024-06-09'),
(33, 17, 2, 3, 'Fun Watch', '2024-06-09'),
(34, 18, 2, 4, 'Very enjoyable', '2024-06-09');

--
-- Triggers `Reviews`
--
DELIMITER $$
CREATE TRIGGER `after_review_insert` AFTER INSERT ON `Reviews` FOR EACH ROW BEGIN
  INSERT INTO Ratings (user_id, movie_id, rating_value)
  VALUES (NEW.user_id, NEW.movie_id, NEW.rating);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `Users`
--

CREATE TABLE `Users` (
  `user_id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `email` varchar(100) NOT NULL,
  `join_date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

--
-- Dumping data for table `Users`
--

INSERT INTO `Users` (`user_id`, `username`, `password`, `email`, `join_date`) VALUES
(17, 'Ryan', 'parcuh-gapzeG-3hipsa', 'Ryan.w.doering@gmail.com', '2024-06-08'),
(18, 'Jeff', 'fiQro0-pobcop-bemcex', 'jeff@gmail.com', '2024-06-09'),
(19, 'Guy', '1234', 'guy@hotmail.com', '2024-06-09');

-- --------------------------------------------------------

--
-- Table structure for table `Watchlist`
--

CREATE TABLE `Watchlist` (
  `watchlist_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `movie_id` int(11) NOT NULL,
  `added_date` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

--
-- Dumping data for table `Watchlist`
--

INSERT INTO `Watchlist` (`watchlist_id`, `user_id`, `movie_id`, `added_date`) VALUES
(1, 17, 1, '2024-06-09 12:52:38'),
(2, 17, 1, '2024-06-09 12:56:29'),
(3, 17, 2, '2024-06-09 12:59:12'),
(4, 17, 3, '2024-06-09 12:59:15'),
(5, 17, 1, '2024-06-09 13:04:23'),
(6, 17, 1, '2024-06-09 13:14:24'),
(7, 17, 1, '2024-06-09 13:18:18'),
(12, 19, 1, '2024-06-09 15:26:24'),
(13, 19, 2, '2024-06-09 15:26:28');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `Movies`
--
ALTER TABLE `Movies`
  ADD PRIMARY KEY (`movie_id`);

--
-- Indexes for table `Ratings`
--
ALTER TABLE `Ratings`
  ADD KEY `user_id` (`user_id`),
  ADD KEY `movie_id` (`movie_id`);

--
-- Indexes for table `Reviews`
--
ALTER TABLE `Reviews`
  ADD PRIMARY KEY (`review_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `movie_id` (`movie_id`);

--
-- Indexes for table `Users`
--
ALTER TABLE `Users`
  ADD PRIMARY KEY (`user_id`);

--
-- Indexes for table `Watchlist`
--
ALTER TABLE `Watchlist`
  ADD PRIMARY KEY (`watchlist_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `movie_id` (`movie_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `Movies`
--
ALTER TABLE `Movies`
  MODIFY `movie_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `Reviews`
--
ALTER TABLE `Reviews`
  MODIFY `review_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT for table `Users`
--
ALTER TABLE `Users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `Watchlist`
--
ALTER TABLE `Watchlist`
  MODIFY `watchlist_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `Ratings`
--
ALTER TABLE `Ratings`
  ADD CONSTRAINT `Ratings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `Users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `Ratings_ibfk_2` FOREIGN KEY (`movie_id`) REFERENCES `Movies` (`movie_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `Reviews`
--
ALTER TABLE `Reviews`
  ADD CONSTRAINT `Reviews_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `Users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `Reviews_ibfk_2` FOREIGN KEY (`movie_id`) REFERENCES `Movies` (`movie_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `Watchlist`
--
ALTER TABLE `Watchlist`
  ADD CONSTRAINT `Watchlist_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `Users` (`user_id`),
  ADD CONSTRAINT `Watchlist_ibfk_2` FOREIGN KEY (`movie_id`) REFERENCES `Movies` (`movie_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
