create database social_network;
use social_network;

create table users (
    user_id int primary key auto_increment,
    username varchar(50) not null unique,
    password varchar(255) not null,
    email varchar(100) not null unique,
    created_at datetime default current_timestamp
);

create table posts (
    post_id int primary key auto_increment,
    user_id int not null,
    content text,
    like_count int default 0,
    comment_count int default 0,
    created_at datetime default current_timestamp,

    foreign key (user_id)
    references users(user_id)
);

create table comments (
    comment_id int primary key auto_increment,
    user_id int not null,
    post_id int not null,
    content text,
    created_at datetime default current_timestamp,

    foreign key (user_id)
    references users(user_id),

    foreign key (post_id)
    references posts(post_id)
);

create table likes (
    like_id int primary key auto_increment,
    user_id int not null,
    post_id int not null,
    created_at datetime default current_timestamp,

    unique(user_id, post_id),

    foreign key (user_id)
    references users(user_id),

    foreign key (post_id)
    references posts(post_id)
);

create table friends (
    friend_ship_id int primary key auto_increment,
    user_id int not null,
    friend_id int not null,
    created_at datetime default current_timestamp,

    foreign key (user_id)
    references users(user_id),

    foreign key (friend_id)
    references users(user_id)
);

create trigger tg_after_like_insert
after insert on likes
for each row
update posts
set like_count = like_count + 1
where post_id = new.post_id;

create trigger tg_after_like_delete
after delete on likes
for each row
update posts
set like_count =
    case
        when like_count > 0 then like_count - 1
        else 0
    end
where post_id = old.post_id;

create trigger tg_after_comment_insert
after insert on comments
for each row
update posts
set comment_count = comment_count + 1
where post_id = new.post_id;

create trigger tg_after_comment_delete
after delete on comments
for each row
update posts
set comment_count =
    case
        when comment_count > 0 then comment_count - 1
        else 0
    end
where post_id = old.post_id;

delimiter //

create trigger tg_before_friend_insert
before insert on friends
for each row
begin

    if new.user_id = new.friend_id then
        signal sqlstate '45000'
        set message_text = 'khong the ket ban voi chinh minh';

    elseif exists (
        select 1
        from friends
        where user_id = new.user_id
        and friend_id = new.friend_id
    ) then

        signal sqlstate '45000'
        set message_text = 'da ton tai moi quan he ban be';

    elseif exists (
        select 1
        from friends
        where user_id = new.friend_id
        and friend_id = new.user_id
    ) then

        signal sqlstate '45000'
        set message_text = 'loi moi ket ban dao chieu da ton tai';

    end if;

end //

delimiter ;