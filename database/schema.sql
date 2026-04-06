--
-- PostgreSQL database dump
--


-- Dumped from database version 15.15 (Debian 15.15-1.pgdg13+1)
-- Dumped by pg_dump version 15.15 (Debian 15.15-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: workschedule; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA workschedule;


ALTER SCHEMA workschedule OWNER TO postgres;

--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: workschedule; Owner: postgres
--

CREATE FUNCTION workschedule.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


ALTER FUNCTION workschedule.update_updated_at_column() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_log; Type: TABLE; Schema: workschedule; Owner: postgres
--

CREATE TABLE workschedule.audit_log (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    action character varying(50) NOT NULL,
    table_name character varying(50) NOT NULL,
    record_id uuid NOT NULL,
    old_values jsonb,
    new_values jsonb,
    ip_address inet,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE workschedule.audit_log OWNER TO postgres;

--
-- Name: availability; Type: TABLE; Schema: workschedule; Owner: postgres
--

CREATE TABLE workschedule.availability (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    employee_id uuid NOT NULL,
    day_of_week integer NOT NULL,
    unavailable boolean DEFAULT false,
    unavailable_reason character varying(100),
    start_time time without time zone,
    end_time time without time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT availability_day_of_week_check CHECK (((day_of_week >= 0) AND (day_of_week <= 6)))
);


ALTER TABLE workschedule.availability OWNER TO postgres;

--
-- Name: employees; Type: TABLE; Schema: workschedule; Owner: postgres
--

CREATE TABLE workschedule.employees (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(150),
    phone character varying(20),
    identification character varying(50),
    weekly_hours_target integer DEFAULT 44 NOT NULL,
    max_daily_hours integer DEFAULT 8 NOT NULL,
    hire_date date DEFAULT CURRENT_DATE NOT NULL,
    is_active boolean DEFAULT true,
    notes text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT employees_max_daily_hours_check CHECK ((max_daily_hours <= 9)),
    CONSTRAINT employees_weekly_hours_target_check CHECK ((weekly_hours_target <= 44))
);


ALTER TABLE workschedule.employees OWNER TO postgres;

--
-- Name: schedule_conflicts; Type: TABLE; Schema: workschedule; Owner: postgres
--

CREATE TABLE workschedule.schedule_conflicts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    schedule_id uuid NOT NULL,
    conflict_type character varying(50) NOT NULL,
    description text NOT NULL,
    resolved_by uuid,
    resolution_action character varying(100),
    resolved_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE workschedule.schedule_conflicts OWNER TO postgres;

--
-- Name: schedules; Type: TABLE; Schema: workschedule; Owner: postgres
--

CREATE TABLE workschedule.schedules (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    employee_id uuid NOT NULL,
    shift_type_id uuid,
    schedule_date date NOT NULL,
    start_time time without time zone NOT NULL,
    end_time time without time zone NOT NULL,
    hours_worked numeric(4,2) NOT NULL,
    break_minutes integer DEFAULT 0,
    status character varying(20) DEFAULT 'confirmed'::character varying,
    notes text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT schedules_hours_worked_check CHECK (((hours_worked > (0)::numeric) AND (hours_worked <= 9.0))),
    CONSTRAINT schedules_status_check CHECK (((status)::text = ANY ((ARRAY['confirmed'::character varying, 'pending'::character varying, 'cancelled'::character varying, 'swapped'::character varying])::text[]))),
    CONSTRAINT valid_time_range CHECK ((end_time > start_time))
);


ALTER TABLE workschedule.schedules OWNER TO postgres;

--
-- Name: shift_types; Type: TABLE; Schema: workschedule; Owner: postgres
--

CREATE TABLE workschedule.shift_types (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    name character varying(50) NOT NULL,
    start_time time without time zone NOT NULL,
    end_time time without time zone NOT NULL,
    max_hours numeric(4,2) NOT NULL,
    color_code character varying(7) DEFAULT '#3498db'::character varying,
    is_default boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT shift_types_max_hours_check CHECK ((max_hours <= 9.0))
);


ALTER TABLE workschedule.shift_types OWNER TO postgres;

--
-- Name: user_preferences; Type: TABLE; Schema: workschedule; Owner: postgres
--

CREATE TABLE workschedule.user_preferences (
    user_id uuid NOT NULL,
    weekly_work_days integer[] DEFAULT '{1,2,3,4,5}'::integer[],
    min_rest_hours_between_shifts integer DEFAULT 12,
    max_consecutive_work_days integer DEFAULT 6,
    auto_assign_weekends boolean DEFAULT false,
    notification_email boolean DEFAULT true,
    notification_sms boolean DEFAULT false,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE workschedule.user_preferences OWNER TO postgres;

--
-- Name: users; Type: TABLE; Schema: workschedule; Owner: postgres
--

CREATE TABLE workschedule.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    email character varying(150) NOT NULL,
    password_hash character varying(255) NOT NULL,
    full_name character varying(100) NOT NULL,
    role character varying(20) DEFAULT 'manager'::character varying NOT NULL,
    company_name character varying(100),
    phone character varying(20),
    timezone character varying(50) DEFAULT 'America/El_Salvador'::character varying,
    is_active boolean DEFAULT true,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT users_role_check CHECK (((role)::text = ANY ((ARRAY['admin'::character varying, 'manager'::character varying])::text[])))
);


ALTER TABLE workschedule.users OWNER TO postgres;

--
-- Name: vw_weekly_compliance; Type: VIEW; Schema: workschedule; Owner: postgres
--

CREATE VIEW workschedule.vw_weekly_compliance AS
 SELECT e.full_name AS employee_name,
    u.company_name,
    date_trunc('week'::text, (s.schedule_date)::timestamp with time zone) AS week_start,
    sum(s.hours_worked) AS total_hours,
    count(*) AS days_worked,
    max(s.hours_worked) AS max_daily_hours,
        CASE
            WHEN (sum(s.hours_worked) > (44)::numeric) THEN 'EXCEDE 44HRS (ILEGAL)'::text
            WHEN (max(s.hours_worked) > (9)::numeric) THEN 'EXCEDE 9HRS DIARIAS (ILEGAL)'::text
            WHEN (count(*) > 6) THEN 'EXCEDE 6 DÍAS CONSECUTIVOS (ILEGAL)'::text
            ELSE 'CUMPLE LEY'::text
        END AS compliance_status
   FROM ((workschedule.schedules s
     JOIN workschedule.employees e ON ((s.employee_id = e.id)))
     JOIN workschedule.users u ON ((e.user_id = u.id)))
  WHERE ((s.status)::text = 'confirmed'::text)
  GROUP BY e.full_name, u.company_name, (date_trunc('week'::text, (s.schedule_date)::timestamp with time zone));


ALTER TABLE workschedule.vw_weekly_compliance OWNER TO postgres;

--
-- Name: audit_log audit_log_pkey; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.audit_log
    ADD CONSTRAINT audit_log_pkey PRIMARY KEY (id);


--
-- Name: availability availability_employee_id_day_of_week_key; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.availability
    ADD CONSTRAINT availability_employee_id_day_of_week_key UNIQUE (employee_id, day_of_week);


--
-- Name: availability availability_pkey; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.availability
    ADD CONSTRAINT availability_pkey PRIMARY KEY (id);


--
-- Name: employees employees_identification_key; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.employees
    ADD CONSTRAINT employees_identification_key UNIQUE (identification);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (id);


--
-- Name: employees employees_user_id_identification_key; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.employees
    ADD CONSTRAINT employees_user_id_identification_key UNIQUE (user_id, identification);


--
-- Name: schedule_conflicts schedule_conflicts_pkey; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.schedule_conflicts
    ADD CONSTRAINT schedule_conflicts_pkey PRIMARY KEY (id);


--
-- Name: schedules schedules_employee_id_schedule_date_key; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.schedules
    ADD CONSTRAINT schedules_employee_id_schedule_date_key UNIQUE (employee_id, schedule_date);


--
-- Name: schedules schedules_pkey; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.schedules
    ADD CONSTRAINT schedules_pkey PRIMARY KEY (id);


--
-- Name: shift_types shift_types_pkey; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.shift_types
    ADD CONSTRAINT shift_types_pkey PRIMARY KEY (id);


--
-- Name: shift_types shift_types_user_id_name_key; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.shift_types
    ADD CONSTRAINT shift_types_user_id_name_key UNIQUE (user_id, name);


--
-- Name: user_preferences user_preferences_pkey; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.user_preferences
    ADD CONSTRAINT user_preferences_pkey PRIMARY KEY (user_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: idx_audit_log_user_time; Type: INDEX; Schema: workschedule; Owner: postgres
--

CREATE INDEX idx_audit_log_user_time ON workschedule.audit_log USING btree (user_id, created_at DESC);


--
-- Name: idx_availability_employee; Type: INDEX; Schema: workschedule; Owner: postgres
--

CREATE INDEX idx_availability_employee ON workschedule.availability USING btree (employee_id, day_of_week);


--
-- Name: idx_employees_user_active; Type: INDEX; Schema: workschedule; Owner: postgres
--

CREATE INDEX idx_employees_user_active ON workschedule.employees USING btree (user_id, is_active);


--
-- Name: idx_schedules_employee_date; Type: INDEX; Schema: workschedule; Owner: postgres
--

CREATE INDEX idx_schedules_employee_date ON workschedule.schedules USING btree (employee_id, schedule_date);


--
-- Name: idx_schedules_user_date; Type: INDEX; Schema: workschedule; Owner: postgres
--

CREATE INDEX idx_schedules_user_date ON workschedule.schedules USING btree (user_id, schedule_date);


--
-- Name: employees trg_employees_updated_at; Type: TRIGGER; Schema: workschedule; Owner: postgres
--

CREATE TRIGGER trg_employees_updated_at BEFORE UPDATE ON workschedule.employees FOR EACH ROW EXECUTE FUNCTION workschedule.update_updated_at_column();


--
-- Name: schedules trg_schedules_updated_at; Type: TRIGGER; Schema: workschedule; Owner: postgres
--

CREATE TRIGGER trg_schedules_updated_at BEFORE UPDATE ON workschedule.schedules FOR EACH ROW EXECUTE FUNCTION workschedule.update_updated_at_column();


--
-- Name: users trg_users_updated_at; Type: TRIGGER; Schema: workschedule; Owner: postgres
--

CREATE TRIGGER trg_users_updated_at BEFORE UPDATE ON workschedule.users FOR EACH ROW EXECUTE FUNCTION workschedule.update_updated_at_column();


--
-- Name: audit_log audit_log_user_id_fkey; Type: FK CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.audit_log
    ADD CONSTRAINT audit_log_user_id_fkey FOREIGN KEY (user_id) REFERENCES workschedule.users(id) ON DELETE CASCADE;


--
-- Name: availability availability_employee_id_fkey; Type: FK CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.availability
    ADD CONSTRAINT availability_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES workschedule.employees(id) ON DELETE CASCADE;


--
-- Name: employees employees_user_id_fkey; Type: FK CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.employees
    ADD CONSTRAINT employees_user_id_fkey FOREIGN KEY (user_id) REFERENCES workschedule.users(id) ON DELETE CASCADE;


--
-- Name: schedule_conflicts schedule_conflicts_resolved_by_fkey; Type: FK CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.schedule_conflicts
    ADD CONSTRAINT schedule_conflicts_resolved_by_fkey FOREIGN KEY (resolved_by) REFERENCES workschedule.users(id);


--
-- Name: schedule_conflicts schedule_conflicts_schedule_id_fkey; Type: FK CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.schedule_conflicts
    ADD CONSTRAINT schedule_conflicts_schedule_id_fkey FOREIGN KEY (schedule_id) REFERENCES workschedule.schedules(id) ON DELETE CASCADE;


--
-- Name: schedules schedules_employee_id_fkey; Type: FK CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.schedules
    ADD CONSTRAINT schedules_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES workschedule.employees(id) ON DELETE CASCADE;


--
-- Name: schedules schedules_shift_type_id_fkey; Type: FK CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.schedules
    ADD CONSTRAINT schedules_shift_type_id_fkey FOREIGN KEY (shift_type_id) REFERENCES workschedule.shift_types(id);


--
-- Name: schedules schedules_user_id_fkey; Type: FK CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.schedules
    ADD CONSTRAINT schedules_user_id_fkey FOREIGN KEY (user_id) REFERENCES workschedule.users(id) ON DELETE CASCADE;


--
-- Name: shift_types shift_types_user_id_fkey; Type: FK CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.shift_types
    ADD CONSTRAINT shift_types_user_id_fkey FOREIGN KEY (user_id) REFERENCES workschedule.users(id) ON DELETE CASCADE;


--
-- Name: user_preferences user_preferences_user_id_fkey; Type: FK CONSTRAINT; Schema: workschedule; Owner: postgres
--

ALTER TABLE ONLY workschedule.user_preferences
    ADD CONSTRAINT user_preferences_user_id_fkey FOREIGN KEY (user_id) REFERENCES workschedule.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--


