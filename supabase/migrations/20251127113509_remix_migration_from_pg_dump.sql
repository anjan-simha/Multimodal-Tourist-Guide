CREATE EXTENSION IF NOT EXISTS "pg_graphql";
CREATE EXTENSION IF NOT EXISTS "pg_stat_statements";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "plpgsql";
CREATE EXTENSION IF NOT EXISTS "supabase_vault";
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
--
-- PostgreSQL database dump
--


-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.7

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--



--
-- Name: handle_new_user(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.handle_new_user() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
BEGIN
  INSERT INTO public.profiles (user_id, home_address, travel_preferences)
  VALUES (new.id, NULL, '{}'::jsonb);
  RETURN new;
END;
$$;


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;


SET default_table_access_method = heap;

--
-- Name: destination_ratings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.destination_ratings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    destination_name text NOT NULL,
    rating integer,
    review text,
    visited_date date,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT destination_ratings_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: favorite_destinations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.favorite_destinations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    destination_name text NOT NULL,
    category text,
    location text,
    notes text,
    created_at timestamp with time zone DEFAULT now()
);


--
-- Name: profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profiles (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    home_address text,
    travel_preferences jsonb DEFAULT '{}'::jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    preferred_language character varying(10) DEFAULT 'en'::character varying,
    notification_preferences jsonb DEFAULT '{}'::jsonb,
    accessibility_needs text[]
);


--
-- Name: trip_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trip_history (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    itinerary jsonb NOT NULL,
    trip_date timestamp with time zone,
    rating integer,
    notes text,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    CONSTRAINT trip_history_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: destination_ratings destination_ratings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destination_ratings
    ADD CONSTRAINT destination_ratings_pkey PRIMARY KEY (id);


--
-- Name: favorite_destinations favorite_destinations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favorite_destinations
    ADD CONSTRAINT favorite_destinations_pkey PRIMARY KEY (id);


--
-- Name: favorite_destinations favorite_destinations_user_id_destination_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favorite_destinations
    ADD CONSTRAINT favorite_destinations_user_id_destination_name_key UNIQUE (user_id, destination_name);


--
-- Name: profiles profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_pkey PRIMARY KEY (id);


--
-- Name: profiles profiles_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_user_id_key UNIQUE (user_id);


--
-- Name: trip_history trip_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_history
    ADD CONSTRAINT trip_history_pkey PRIMARY KEY (id);


--
-- Name: profiles update_profiles_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: trip_history update_trip_history_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_trip_history_updated_at BEFORE UPDATE ON public.trip_history FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: destination_ratings destination_ratings_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.destination_ratings
    ADD CONSTRAINT destination_ratings_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: favorite_destinations favorite_destinations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favorite_destinations
    ADD CONSTRAINT favorite_destinations_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: profiles profiles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: trip_history trip_history_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trip_history
    ADD CONSTRAINT trip_history_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: favorite_destinations Users can create their own favorites; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can create their own favorites" ON public.favorite_destinations FOR INSERT WITH CHECK ((auth.uid() = user_id));


--
-- Name: destination_ratings Users can create their own ratings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can create their own ratings" ON public.destination_ratings FOR INSERT WITH CHECK ((auth.uid() = user_id));


--
-- Name: trip_history Users can create their own trip history; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can create their own trip history" ON public.trip_history FOR INSERT WITH CHECK ((auth.uid() = user_id));


--
-- Name: favorite_destinations Users can delete their own favorites; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can delete their own favorites" ON public.favorite_destinations FOR DELETE USING ((auth.uid() = user_id));


--
-- Name: destination_ratings Users can delete their own ratings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can delete their own ratings" ON public.destination_ratings FOR DELETE USING ((auth.uid() = user_id));


--
-- Name: trip_history Users can delete their own trip history; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can delete their own trip history" ON public.trip_history FOR DELETE USING ((auth.uid() = user_id));


--
-- Name: profiles Users can insert their own profile; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can insert their own profile" ON public.profiles FOR INSERT WITH CHECK ((auth.uid() = user_id));


--
-- Name: profiles Users can update their own profile; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can update their own profile" ON public.profiles FOR UPDATE USING ((auth.uid() = user_id));


--
-- Name: destination_ratings Users can update their own ratings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can update their own ratings" ON public.destination_ratings FOR UPDATE USING ((auth.uid() = user_id));


--
-- Name: trip_history Users can update their own trip history; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can update their own trip history" ON public.trip_history FOR UPDATE USING ((auth.uid() = user_id));


--
-- Name: favorite_destinations Users can view their own favorites; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view their own favorites" ON public.favorite_destinations FOR SELECT USING ((auth.uid() = user_id));


--
-- Name: profiles Users can view their own profile; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view their own profile" ON public.profiles FOR SELECT USING ((auth.uid() = user_id));


--
-- Name: destination_ratings Users can view their own ratings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view their own ratings" ON public.destination_ratings FOR SELECT USING ((auth.uid() = user_id));


--
-- Name: trip_history Users can view their own trip history; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "Users can view their own trip history" ON public.trip_history FOR SELECT USING ((auth.uid() = user_id));


--
-- Name: destination_ratings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.destination_ratings ENABLE ROW LEVEL SECURITY;

--
-- Name: favorite_destinations; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.favorite_destinations ENABLE ROW LEVEL SECURITY;

--
-- Name: profiles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

--
-- Name: trip_history; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.trip_history ENABLE ROW LEVEL SECURITY;

--
-- PostgreSQL database dump complete
--


