create database session12;
use session12;

create table users (
    user_id int auto_increment primary key,
    username varchar(50) not null unique,
    password varchar(255) not null,
    email varchar(100) not null unique,
    created_at datetime default current_timestamp
);

create table posts (
    post_id int auto_increment primary key,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(user_id)
);

create table comments (
    comment_id int auto_increment primary key,
    post_id int,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (post_id) references posts(post_id),
    foreign key (user_id) references users(user_id)
);

create table friends (
    user_id int,
    friend_id int,
    status varchar(20),
    foreign key (user_id) references users(user_id),
    foreign key (friend_id) references users(user_id)
);

create table likes (
    user_id int,
    post_id int,
    foreign key (user_id) references users(user_id),
    foreign key (post_id) references posts(post_id)
);

insert into users (username, password, email) values
('an123', '123', 'an@gmail.com'),
('binh99', '123', 'binh@gmail.com'),
('chi88', '123', 'chi@gmail.com'),
('dung77', '123', 'dung@gmail.com'),
('em66', '123', 'em@gmail.com'),
('phuc55', '123', 'phuc@gmail.com'),
('giang44', '123', 'giang@gmail.com'),
('han33', '123', 'han@gmail.com'),
('khoa22', '123', 'khoa@gmail.com'),
('linh11', '123', 'linh@gmail.com');

insert into posts (user_id, content) values
(1, 'bai viet so 1'),
(1, 'bai viet so 2'),
(2, 'hello world'),
(3, 'hoc sql that vui'),
(4, 'toi yeu lap trinh'),
(5, 'mysql rat hay'),
(6, 'hom nay troi dep'),
(7, 'dang hoc procedure'),
(8, 'dang hoc view'),
(9, 'dang hoc index'),
(10, 'hoan thanh bai tap');

insert into comments (user_id, post_id, content) values
(2, 1, 'bai viet hay'),
(3, 1, 'toi dong y'),
(4, 2, 'hay lam'),
(5, 3, 'qua chuan'),
(6, 4, 'rat huu ich'),
(7, 5, 'hay'),
(8, 6, 'ok'),
(9, 7, 'tot'),
(10, 8, 'on ap'),
(1, 9, 'cam on');

insert into likes values
(2,1),(3,1),(4,1),
(5,2),(6,2),
(7,3),(8,3),
(9,4),(10,4),
(1,5);

insert into friends values
(1,2,'accepted'),
(1,3,'accepted'),
(2,4,'pending'),
(3,5,'accepted'),
(4,6,'pending');

-- bai 2: view public users
create view vw_public_users as
select user_id, username, created_at
from users;

-- bai 3: index username
create index idx_users_username on users(username);


-- bai 4: procedure create post
delimiter //

create procedure sp_create_post (
    in p_user_id int,
    in p_content text
)
begin
    if exists (select 1 from users where user_id = p_user_id) then
        insert into posts(user_id, content)
        values (p_user_id, p_content);
    else
        signal sqlstate '45000'
        set message_text = 'user khong ton tai';
    end if;
end //

delimiter ;

-- bai 5: recent posts
create view vw_recent_posts as
select *
from posts
where created_at >= now() - interval 7 day;

-- bai 6: index optimize
create index idx_posts_user on posts(user_id);
create index idx_posts_user_time on posts(user_id, created_at);

-- bai 7: count posts
delimiter //

create procedure sp_count_posts (
    in p_user_id int,
    out p_total int
)
begin
    select count(*) into p_total
    from posts
    where user_id = p_user_id;
end //

delimiter ;

-- bai 8: active users
create view vw_active_users as
select *
from users
where username is not null
with check option;

-- bai 9: add friend
delimiter //

create procedure sp_add_friend (
    in p_user_id int,
    in p_friend_id int
)
begin
    if p_user_id = p_friend_id then
        signal sqlstate '45000'
        set message_text = 'khong the ket ban voi chinh minh';
    else
        insert into friends(user_id, friend_id, status)
        values (p_user_id, p_friend_id, 'pending');
    end if;
end //

delimiter ;

-- bai 10: suggest friends
delimiter //

create procedure sp_suggest_friends (
    in p_user_id int,
    in p_limit int
)
begin
    select user_id
    from users
    where user_id <> p_user_id
    limit p_limit;
end //

delimiter ;

-- bai 11: top posts
create index idx_likes_post on likes(post_id);
create view vw_top_posts as
select post_id, count(*) as total_likes
from likes
group by post_id
order by total_likes desc
limit 5;

-- bai 12: add comment
delimiter //

create procedure sp_add_comment (
    in p_user_id int,
    in p_post_id int,
    in p_content text
)
begin
    if not exists (select 1 from users where user_id = p_user_id) then
        signal sqlstate '45000'
        set message_text = 'user khong ton tai';
    elseif not exists (select 1 from posts where post_id = p_post_id) then
        signal sqlstate '45000'
        set message_text = 'post khong ton tai';
    else
        insert into comments(user_id, post_id, content)
        values (p_user_id, p_post_id, p_content);
    end if;
end //

delimiter ;

create view vw_post_comments as
select c.content, u.username, c.created_at
from comments c
join users u on c.user_id = u.user_id;
