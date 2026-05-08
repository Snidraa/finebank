CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 1. ENUMS
CREATE TYPE user_role AS ENUM ('USER', 'ADMIN', 'PREMIUM');
CREATE TYPE transaction_type AS ENUM ('INCOME', 'EXPENSE');
CREATE TYPE recurrence_type AS ENUM ('MONTHLY', 'CUSTOM', 'NONE');
CREATE TYPE bill_status AS ENUM ('PENDING', 'PAID');
CREATE TYPE budget_period AS ENUM ('WEEKLY', 'MONTHLY', 'YEARLY');
CREATE TYPE delivery_method AS ENUM ('EMAIL', 'PUSH');
CREATE TYPE notification_type AS ENUM ('BUDGET_ALERT', 'BILL_REMINDER', 'GOAL_UPDATE', 'SYSTEM_ALERT');
CREATE TYPE notification_trigger AS ENUM ('THRESHOLD_REACHED', 'DUE_DATE_APPROACHING', 'GOAL_ACHIEVED', 'SECURITY_LOGIN');

-- 2. TABLES
CREATE TABLE users (
    id UUID PRIMARY KEY,

    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role user_role NOT NULL DEFAULT 'USER',
    name VARCHAR(255),
    avatar_url TEXT,

    lang VARCHAR(10) NOT NULL DEFAULT 'ru' CHECK (lang ~ '^[a-z]{2}(-[A-Z]{2})?$'),
    timezone VARCHAR(50) NOT NULL DEFAULT 'UTC',
    currency CHAR(3) NOT NULL DEFAULT 'KZT',

	app_theme VARCHAR(10) NOT NULL DEFAULT 'SYSTEM' CHECK (app_theme IN ('LIGHT', 'DARK', 'SYSTEM')),
    notifications_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    notification_settings JSONB NOT NULL DEFAULT '{"BUDGET_ALERT": true, "BILL_REMINDER": true, "GOAL_UPDATE": true}',

    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    email_verified_at TIMESTAMPTZ,
    verification_token TEXT,
    verification_token_expiry TIMESTAMPTZ,

    reset_password_token TEXT,
    reset_password_token_expiry TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 0,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE spaces (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,

    name VARCHAR(255) NOT NULL,
    description TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 0,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE categories (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,

    name VARCHAR(255) NOT NULL,
    type transaction_type NOT NULL,
	icon_name VARCHAR(50),
	description TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 0,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE cards (
    id UUID PRIMARY KEY,
    space_id UUID NOT NULL REFERENCES spaces(id) ON DELETE RESTRICT,

    name VARCHAR(255) NOT NULL,
    provider VARCHAR(20),
	last_four_digits VARCHAR(4) CHECK (last_four_digits ~ '^[0-9]{4}$'),
    description TEXT,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 0,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE bills (
    id UUID PRIMARY KEY,
    space_id UUID NOT NULL REFERENCES spaces(id) ON DELETE RESTRICT,
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,

    name VARCHAR(255) NOT NULL,
    description TEXT,
    amount NUMERIC(15, 2) NOT NULL CHECK (amount > 0),
    status bill_status NOT NULL DEFAULT 'PENDING',

    next_due_date DATE,
    last_paid_date DATE,
    recurrence_type recurrence_type NOT NULL DEFAULT 'NONE',
    recurrence_interval INTEGER CHECK (recurrence_interval > 0),

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 0,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,

	CONSTRAINT check_bill_recurrence CHECK (
		(recurrence_type = 'NONE' AND recurrence_interval IS NULL) OR 
		(recurrence_type != 'NONE' AND recurrence_interval IS NOT NULL AND next_due_date IS NOT NULL)
	)
);

CREATE TABLE transactions (
    id UUID PRIMARY KEY,
    space_id UUID NOT NULL REFERENCES spaces(id) ON DELETE RESTRICT,
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    card_id UUID REFERENCES cards(id) ON DELETE SET NULL,
    bill_id UUID REFERENCES bills(id) ON DELETE SET NULL,

    amount NUMERIC(15, 2) NOT NULL CHECK (amount > 0),
    type transaction_type NOT NULL,
    transaction_time TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    description TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 0,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE budgets (
    id UUID PRIMARY KEY,
    space_id UUID NOT NULL REFERENCES spaces(id) ON DELETE RESTRICT,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,

    name VARCHAR(255) NOT NULL,
    description TEXT,
    amount_limit NUMERIC(15, 2) NOT NULL CHECK (amount_limit > 0),
    period budget_period NOT NULL,
    type transaction_type NOT NULL,

    start_date DATE NOT NULL,
    end_date DATE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 0,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT check_budget_dates CHECK (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT check_budget_target CHECK (space_id IS NOT NULL OR category_id IS NOT NULL)
);

CREATE TABLE goals (
    id UUID PRIMARY KEY,
    space_id UUID NOT NULL REFERENCES spaces(id) ON DELETE RESTRICT,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,

    name VARCHAR(255) NOT NULL,
    description TEXT,
    target_amount NUMERIC(15, 2) NOT NULL CHECK (target_amount > 0),
    type transaction_type NOT NULL DEFAULT 'INCOME',

    deadline DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 0,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT check_goal_deadline CHECK (deadline IS NULL OR deadline >= CURRENT_DATE)
);

CREATE TABLE notifications (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    space_id UUID REFERENCES spaces(id) ON DELETE SET NULL,

    transaction_id UUID REFERENCES transactions(id) ON DELETE SET NULL,
    bill_id UUID REFERENCES bills(id) ON DELETE SET NULL,
    budget_id UUID REFERENCES budgets(id) ON DELETE SET NULL,
    goal_id UUID REFERENCES goals(id) ON DELETE SET NULL,

    type notification_type NOT NULL,
    trigger notification_trigger NOT NULL,
    message TEXT NOT NULL,
    delivery_method delivery_method NOT NULL DEFAULT 'PUSH',

    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    scheduled_time TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version INTEGER NOT NULL DEFAULT 0,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE
);

-- 3. INDEXES
-- === UNIQUE INDEXES ===
CREATE UNIQUE INDEX idx_users_email_active ON users(email) WHERE is_deleted = FALSE;
CREATE UNIQUE INDEX idx_spaces_user_name_active ON spaces(user_id, name) WHERE is_deleted = FALSE;
CREATE UNIQUE INDEX idx_categories_user_name_type_active ON categories(user_id, name, type) WHERE is_deleted = FALSE;
CREATE UNIQUE INDEX idx_cards_space_name_active ON cards(space_id, name) WHERE is_deleted = FALSE;
CREATE UNIQUE INDEX idx_bills_space_name_active ON bills(space_id, name) WHERE is_deleted = FALSE;
CREATE UNIQUE INDEX idx_budgets_space_category_period_active ON budgets(space_id, category_id, period) WHERE is_deleted = FALSE;

-- === PERFORMANCE INDEXES ===
CREATE INDEX idx_categories_user_active ON categories(user_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_bills_pending_due_date ON bills(next_due_date) WHERE is_deleted = FALSE AND status = 'PENDING';
CREATE INDEX idx_transactions_space_time ON transactions(space_id, transaction_time) WHERE is_deleted = FALSE;
CREATE INDEX idx_transactions_category_time ON transactions(category_id, transaction_time) WHERE is_deleted = FALSE;
CREATE INDEX idx_transactions_card_active ON transactions(card_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_goals_space_active ON goals(space_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_notifications_unread ON notifications(user_id) WHERE is_read = FALSE AND is_deleted = FALSE;

-- === SYSTEM/SECURITY INDEXES ===
CREATE INDEX idx_users_verification_token ON users(verification_token) WHERE verification_token IS NOT NULL;
CREATE INDEX idx_users_reset_password_token ON users(reset_password_token) WHERE reset_password_token IS NOT NULL;

-- === TRIGGERS ===
CREATE TRIGGER update_users_modtime BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_spaces_modtime BEFORE UPDATE ON spaces FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_categories_modtime BEFORE UPDATE ON categories FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_cards_modtime BEFORE UPDATE ON cards FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_bills_modtime BEFORE UPDATE ON bills FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_transactions_modtime BEFORE UPDATE ON transactions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_budgets_modtime BEFORE UPDATE ON budgets FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_goals_modtime BEFORE UPDATE ON goals FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_notifications_modtime BEFORE UPDATE ON notifications FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
