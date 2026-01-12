use social_network_pro;
-- B1
delimiter $$   
create procedure inforUsers(p_user_id int)
begin
select post_id,content,created_at from posts
    where user_id = p_user_id;
end $$
call inforUsers(1);
drop procedure inforUsers;

-- B2
delimiter $$   
create procedure CalculatePostLikes(p_post_id int,out total_likes int)
begin
set total_likes = (select count(*) from likes
    where post_id = p_post_id);
end $$
call CalculatePostLikes(101, @total_likes);
select @total_likes
drop procedure CalculatePostLikes

-- B3
delimiter //
create procedure CalculateBonusPoints(p_user_id int, inout p_bonus_points int)
begin
	declare total_posts int;
	set total_posts = (select count(*) from posts where user_id = p_user_id);
	if total_posts >= 20 then
		set p_bonus_points = p_bonus_points + 100;
	elseif total_posts >= 10 then
		set p_bonus_points = p_bonus_points + 50;
	end if;
end //
set @bonus = 100;
call CalculateBonusPoints(5, @bonus);
select @bonus
drop procedure CalculateBonusPoints
-- B4
delimiter //
create procedure CreatePostWithValidation(in p_user_id int,in p_content text,out result_message varchar(255))
begin
	if char_length(p_content) < 5 then	
		set result_message = 'nội dung quá ngắn';
    else
		insert into posts (user_id, content, created_at)
		values (p_user_id, p_content, now());
		set result_message = 'thêm bài viết thành công';
	end if;
end //
set @msg = '';
call CreatePostWithValidation(1, 'okưdewfrgethryjtu', @rs);
select @rs;
drop procedure CreatePostWithValidation;
-- B5
delimiter //
create procedure calculateuseractivityscore(in p_user_id int,out activity_score int,out activity_level varchar(50))
begin
	declare post_count int default 0;
    declare comment_count int default 0;
    declare received_likes int default 0;
	select count(*) into post_count from posts
	
    where user_id = p_user_id;
    select count(*) into comment_count from comments
    where user_id = p_user_id;
	
    select count(*) into received_likes from likes l
    join posts p on l.post_id = p.post_id
    where p.user_id = p_user_id;
    
    set activity_score = (post_count * 10) + (comment_count * 5) + (received_likes * 3);
    set activity_level = case
		when activity_score > 500 then 'rất tích cực'
        when activity_score >= 200 then 'tích cực'
        else 'bình thường'
        end;
end //
set @score = 0;
set @level = '';
call calculateuseractivityscore(1, @score, @level);
select 1 as user_id, @score as activity_score, @level as activity_level;
drop procedure if exists calculateuseractivityscore;
-- B6
delimiter //

create procedure notifyfriendsonnewpost(
    in p_user_id int,
    in p_content text
)
begin
    declare new_post_id int default 0;
    declare poster_name varchar(100) default '';

    select full_name into poster_name
    from users
    where user_id = p_user_id
    limit 1;

    if poster_name is null or trim(poster_name) = '' then
        signal sqlstate '45000'
        set message_text = 'người dùng không tồn tại';
    end if;

    insert into posts (user_id, content, created_at)
    values (p_user_id, p_content, now());

    insert into notifications (user_id, type, content, created_at)
    select 
        case 
            when f.user_id = p_user_id then f.friend_id
            else f.user_id
        end,
        'new_post',
        concat(poster_name, ' đã đăng một bài viết mới'),
        now()
    from friends f
    where f.status = 'accepted'
      and (f.user_id = p_user_id or f.friend_id = p_user_id)
      and case 
            when f.user_id = p_user_id then f.friend_id
            else f.user_id
          end != p_user_id;
end //

call notifyfriendsonnewpost(5, 'hôm nay trời đẹp quá');

select * from posts order by post_id desc limit 1;

select * from notifications 
where type = 'new_post' 
order by created_at desc 
limit 5;

drop procedure  notifyfriendsonnewpost;