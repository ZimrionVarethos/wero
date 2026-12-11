-- Run only in a disposable/staging Supabase project after both new migrations.
-- This file intentionally contains no production user IDs or credentials.
begin;
-- Supply existing test accounts in your test harness, set request.jwt.claim.sub
-- to the resident UUID and SET LOCAL ROLE authenticated before calling:
-- select public.submit_sos('<fixed-request-uuid>','PRIVATE',-7.5,110.4,10,'Simulasi');
-- Repeat with the same request UUID and assert one row and the same case ID.
-- Reject latitude 91, longitude 181, accuracy <0, overlong notes, and no session.
-- Switch session to an unrelated resident and assert the private row is hidden.
-- In two API sessions, offer the same case simultaneously: one 200, one 409.
-- For the assigned responder, assert OFFERED->EN_ROUTE is 409, then
-- OFFERED->ACCEPTED->EN_ROUTE->ARRIVED succeeds. Unassigned users get 403.
rollback;
