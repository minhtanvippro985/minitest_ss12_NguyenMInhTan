create database SocialNetwork ;
use SocialNetwork ;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) 
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ,
    FOREIGN KEY (user_id) REFERENCES users(user_id) 
);


CREATE TABLE friends (
    user_id INT NOT NULL,
    friend_id INT NOT NULL,
    status ENUM('pending','accepted','rejected') DEFAULT 'pending',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ,
    FOREIGN KEY (friend_id) REFERENCES users(user_id) ,
    CHECK (user_id != friend_id)
);


CREATE TABLE likes (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) 
);


INSERT INTO users(username, password, email)
VALUES 
('DuongSo', 'pass123', 'Gnoudmal@example.com'),
('AnhTC', 'pass123', 'anhtc@example.com'),
('carol', 'pass123', 'carol@example.com');

INSERT INTO posts(user_id, content)
VALUES
(1, 'Nộp bài đi các em!'),
(2, 'Nhớ meeting nhé!'),
(3, 'Hôm nay chúng ta học bài 12!');

INSERT INTO likes(user_id, post_id)
VALUES
(2, 1),
(3, 1),
(1, 2);

INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Thầy Dương chất quá!'),
(2, 3, 'Thầy ơi còn cứu được không ạ!'),
(3, 1, 'Thầy ơi, meeting nhưng quên gửi link ạ :(((.');

INSERT INTO friends(user_id, friend_id, status)
VALUES
(1, 2, 'accepted'),
(1, 3, 'pending'),
(2, 3, 'accepted');


-- req 1
CREATE VIEW vw_UserInfo AS 
SELECT user_id, username, email, created_at FROM users;

SELECT * FROM users;


-- req 2
CREATE VIEW vw_PostStatistics AS 
SELECT  P.post_id , P.content , U.username ,COUNT(L.user_id) AS 'LIKES' , COUNT(C.user_id) AS 'COMMENTS'
FROM  posts P 
LEFT JOIN users U ON P.user_id = U.user_id 
LEFT JOIN likes L ON P.post_id = L.post_id
LEFT JOIN comments C ON P.post_id = C.post_id 
GROUP BY P.post_id;



-- req 3 

DELIMITER //

CREATE PROCEDURE CreateNewAccount(
	IN inputUsername VARCHAR(50) ,
    IN inputPassword VARCHAR(50),
    IN inputEmail VARCHAR(50) ,
    OUT message VARCHAR(50) )
BEGIN 
	IF exists ( SELECT 1 FROM users WHERE inputEmail = email or inputUsername = username) THEN
		SET message = 'email da duoc su dung';
    ELSE 
		SET message = 'tao tai khoan thanh cong';
		INSERT INTO users(username,password,email)
        VALUES (inputUsername,inputPassword,inputEmail);
        END IF;


END //

DELIMITER ;


-- 
SET @outputmessage = '';
CALL CreateNewAccount('yes KINGNO' , '123456','omgggo@gmail.com' , @outputmessage);
SELECT @outputmessage AS result;

SELECT * FROM users


DELIMITER //
CREATE PROCEDURE sp_CreatePost(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_post_id INT
)
BEGIN
    INSERT INTO posts (user_id, content) VALUES (p_user_id, p_content);
    SET p_post_id = LAST_INSERT_ID();
END //
DELIMITER ;

DELIMITER //
-- REQ-05: Lấy danh sách bạn bè phân trang
CREATE PROCEDURE sp_GetFriends(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT u.username, u.email
    FROM friends f
    JOIN users u ON f.friend_id = u.user_id
    WHERE f.user_id = p_user_id AND f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;
END //

DELIMITER ;