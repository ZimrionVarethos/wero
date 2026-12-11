

grant select, insert, update on public.profiles to authenticated;
grant select, insert, update on public.community_posts to authenticated;
grant select, insert, update, delete on public.community_post_images to authenticated;
grant select, insert, update, delete on public.community_post_hazards to authenticated;
grant select, insert on public.community_reports to authenticated;
grant select, insert, update on public.user_preferences to authenticated;
grant select, insert, update, delete on public.user_devices to authenticated;

notify pgrst, 'reload schema';
