-- 12 Week Year OS - Database Schema
-- Run this in Supabase SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table (extends Supabase auth)
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    display_name TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Goals table
CREATE TABLE IF NOT EXISTS goals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    week_number INTEGER NOT NULL CHECK (week_number >= 1 AND week_number <= 12),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tactics table
CREATE TABLE IF NOT EXISTS tactics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    goal_id UUID NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    is_completed BOOLEAN DEFAULT false,
    due_day_of_week INTEGER, -- 1=Monday, 7=Sunday
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Weekly Scores table
CREATE TABLE IF NOT EXISTS weekly_scores (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    week_number INTEGER NOT NULL CHECK (week_number >= 1 AND week_number <= 12),
    year INTEGER NOT NULL DEFAULT EXTRACT(YEAR FROM NOW())::INTEGER,
    score DECIMAL(5,2) NOT NULL DEFAULT 0,
    completed_tactics INTEGER NOT NULL DEFAULT 0,
    total_tactics INTEGER NOT NULL DEFAULT 0,
    wam_completed BOOLEAN DEFAULT false,
    wam_completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE(user_id, week_number, year)
);

-- WAM Sessions table
CREATE TABLE IF NOT EXISTS wam_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    week_number INTEGER NOT NULL,
    status TEXT NOT NULL DEFAULT 'in_progress' CHECK (status IN ('in_progress', 'completed', 'abandoned')),
    started_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- WAM Messages table
CREATE TABLE IF NOT EXISTS wam_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    session_id UUID NOT NULL REFERENCES wam_sessions(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    is_from_user BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_goals_user_week ON goals(user_id, week_number);
CREATE INDEX IF NOT EXISTS idx_tactics_goal ON tactics(goal_id);
CREATE INDEX IF NOT EXISTS idx_weekly_scores_user ON weekly_scores(user_id, week_number, year);
CREATE INDEX IF NOT EXISTS idx_wam_messages_session ON wam_messages(session_id);

-- Row Level Security (RLS) Policies
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE tactics ENABLE ROW LEVEL SECURITY;
ALTER TABLE weekly_scores ENABLE ROW LEVEL SECURITY;
ALTER TABLE wam_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE wam_messages ENABLE ROW LEVEL SECURITY;

-- Users: Users can only read their own data
CREATE POLICY "Users can read own data" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own data" ON users
    FOR UPDATE USING (auth.uid() = id);

-- Goals: Users can only access their own goals
CREATE POLICY "Users can read own goals" ON goals
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own goals" ON goals
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own goals" ON goals
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own goals" ON goals
    FOR DELETE USING (auth.uid() = user_id);

-- Tactics: Users can only access their own tactics
CREATE POLICY "Users can read own tactics" ON tactics
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM goals WHERE goals.id = tactics.goal_id AND goals.user_id = auth.uid())
    );

CREATE POLICY "Users can insert own tactics" ON tactics
    FOR INSERT WITH CHECK (
        EXISTS (SELECT 1 FROM goals WHERE goals.id = tactics.goal_id AND goals.user_id = auth.uid())
    );

CREATE POLICY "Users can update own tactics" ON tactics
    FOR UPDATE USING (
        EXISTS (SELECT 1 FROM goals WHERE goals.id = tactics.goal_id AND goals.user_id = auth.uid())
    );

CREATE POLICY "Users can delete own tactics" ON tactics
    FOR DELETE USING (
        EXISTS (SELECT 1 FROM goals WHERE goals.id = tactics.goal_id AND goals.user_id = auth.uid())
    );

-- Weekly Scores: Users can only access their own scores
CREATE POLICY "Users can read own weekly scores" ON weekly_scores
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own weekly scores" ON weekly_scores
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own weekly scores" ON weekly_scores
    FOR UPDATE USING (auth.uid() = user_id);

-- WAM Sessions: Users can only access their own sessions
CREATE POLICY "Users can read own wam sessions" ON wam_sessions
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own wam sessions" ON wam_sessions
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own wam sessions" ON wam_sessions
    FOR UPDATE USING (auth.uid() = user_id);

-- WAM Messages: Users can only access their own messages
CREATE POLICY "Users can read own wam messages" ON wam_messages
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM wam_sessions WHERE wam_sessions.id = wam_messages.session_id AND wam_sessions.user_id = auth.uid())
    );

CREATE POLICY "Users can insert own wam messages" ON wam_messages
    FOR INSERT WITH CHECK (
        EXISTS (SELECT 1 FROM wam_sessions WHERE wam_sessions.id = wam_messages.session_id AND wam_sessions.user_id = auth.uid())
    );

-- Function to automatically create user record on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.users (id, email, display_name)
    VALUES (NEW.id, NEW.email, NEW.raw_user_meta_data->>'display_name');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger for new user creation
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at trigger to relevant tables
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_goals_updated_at BEFORE UPDATE ON goals
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_tactics_updated_at BEFORE UPDATE ON tactics
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_weekly_scores_updated_at BEFORE UPDATE ON weekly_scores
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
