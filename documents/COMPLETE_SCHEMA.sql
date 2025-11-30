-- ============================================
-- COMPLETE SUPABASE SCHEMA FOR PDSTAILOR ASSISTANT
-- This is a fresh, complete schema for the entire app
-- Run CLEANUP_SUPABASE.sql first if you have existing tables
-- ============================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================
-- TABLE 1: PROFILES (User Accounts)
-- ============================================
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  user_type TEXT NOT NULL CHECK (user_type IN ('tailor', 'customer')),
  full_name TEXT NOT NULL,
  phone TEXT,
  whatsapp_number TEXT,
  email TEXT,
  address TEXT,
  state TEXT,
  country TEXT DEFAULT 'Nigeria',
  profile_picture_url TEXT,
  shop_name TEXT,
  shop_logo_url TEXT,
  business_hours JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 2: CUSTOMERS (Tailor's CRM)
-- ============================================
CREATE TABLE customers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tailor_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  user_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  email TEXT,
  whatsapp_number TEXT,
  gender TEXT CHECK (gender IN ('male', 'female', 'other')),
  address TEXT,
  state TEXT,
  country TEXT DEFAULT 'Nigeria',
  profile_picture_url TEXT,
  notes TEXT,
  total_spent DECIMAL(10,2) DEFAULT 0.00,
  current_balance DECIMAL(10,2) DEFAULT 0.00,
  relationship_type TEXT,
  related_customer_id UUID REFERENCES customers(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 3: MEASUREMENTS
-- ============================================
CREATE TABLE measurements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  measurement_name TEXT NOT NULL,
  measurement_data JSONB NOT NULL,
  created_by UUID REFERENCES profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 4: ORDERS (Jobs/Orders)
-- ============================================
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_number TEXT UNIQUE,
  tailor_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  description TEXT NOT NULL,
  style_category TEXT,
  fabric_type TEXT,
  fabric_supplied BOOLEAN DEFAULT false,
  price DECIMAL(10,2) NOT NULL,
  deposit DECIMAL(10,2) DEFAULT 0.00,
  balance DECIMAL(10,2) GENERATED ALWAYS AS (price - deposit) STORED,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN (
    'pending', 'quote_sent', 'accepted', 'in_progress', 
    'cutting', 'sewing', 'ready_for_fitting', 'fitting_scheduled',
    'completed', 'ready_for_pickup', 'delivered', 'cancelled'
  )),
  priority TEXT DEFAULT 'normal' CHECK (priority IN ('low', 'normal', 'high', 'urgent')),
  expected_completion_date DATE,
  actual_completion_date DATE,
  delivery_date DATE,
  notes TEXT,
  special_instructions TEXT,
  images TEXT[],
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 5: JOBS (Legacy - for backward compatibility)
-- Maps to orders table
-- ============================================
CREATE TABLE jobs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  description TEXT NOT NULL,
  fabric_type TEXT,
  price DECIMAL(10,2) NOT NULL,
  deposit DECIMAL(10,2) DEFAULT 0.00,
  status TEXT NOT NULL DEFAULT 'pending',
  delivery_date TIMESTAMPTZ NOT NULL,
  images TEXT[],
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 6: ORDER STATUS HISTORY
-- ============================================
CREATE TABLE order_status_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  old_status TEXT,
  new_status TEXT NOT NULL,
  changed_by UUID REFERENCES profiles(id),
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 7: APPOINTMENTS
-- ============================================
CREATE TABLE appointments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tailor_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  order_id UUID REFERENCES orders(id) ON DELETE SET NULL,
  appointment_type TEXT NOT NULL CHECK (appointment_type IN (
    'measurement', 'fitting', 'pickup', 'consultation', 'delivery'
  )),
  appointment_date DATE NOT NULL,
  appointment_time TIME NOT NULL,
  duration_minutes INTEGER DEFAULT 30,
  status TEXT DEFAULT 'scheduled' CHECK (status IN (
    'scheduled', 'confirmed', 'completed', 'cancelled', 'no_show'
  )),
  notes TEXT,
  reminder_sent BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 8: PAYMENTS
-- ============================================
CREATE TABLE payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  tailor_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  amount DECIMAL(10,2) NOT NULL,
  payment_type TEXT NOT NULL CHECK (payment_type IN ('deposit', 'balance', 'full', 'partial')),
  payment_method TEXT CHECK (payment_method IN ('cash', 'transfer', 'pos', 'card', 'mobile_money')),
  transaction_reference TEXT,
  receipt_number TEXT,
  status TEXT DEFAULT 'completed' CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
  notes TEXT,
  paid_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 9: GALLERY ITEMS
-- ============================================
CREATE TABLE gallery_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tailor_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  image_path TEXT,
  image_url TEXT,
  category TEXT,
  description TEXT,
  tags TEXT[],
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 10: PORTFOLIO ITEMS
-- ============================================
CREATE TABLE portfolio_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tailor_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  title TEXT,
  description TEXT,
  style_category TEXT,
  image_url TEXT NOT NULL,
  is_public BOOLEAN DEFAULT true,
  likes_count INTEGER DEFAULT 0,
  views_count INTEGER DEFAULT 0,
  order_id UUID REFERENCES orders(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 11: NOTIFICATIONS
-- ============================================
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  notification_type TEXT NOT NULL CHECK (notification_type IN (
    'order_status', 'payment_reminder', 'appointment_reminder', 
    'new_order', 'order_completed', 'fitting_ready', 'delivery_ready'
  )),
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  related_order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  related_appointment_id UUID REFERENCES appointments(id) ON DELETE CASCADE,
  is_read BOOLEAN DEFAULT false,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 12: QUOTES/INVOICES
-- ============================================
CREATE TABLE quotes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  quote_number TEXT UNIQUE,
  tailor_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  items JSONB NOT NULL,
  subtotal DECIMAL(10,2) NOT NULL,
  discount DECIMAL(10,2) DEFAULT 0.00,
  tax DECIMAL(10,2) DEFAULT 0.00,
  total DECIMAL(10,2) NOT NULL,
  status TEXT DEFAULT 'draft' CHECK (status IN ('draft', 'sent', 'accepted', 'rejected', 'expired')),
  valid_until DATE,
  notes TEXT,
  terms_and_conditions TEXT,
  accepted_at TIMESTAMPTZ,
  order_id UUID REFERENCES orders(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLE 13: INVENTORY ITEMS (Optional)
-- ============================================
CREATE TABLE inventory_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  tailor_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  item_name TEXT NOT NULL,
  item_type TEXT CHECK (item_type IN ('fabric', 'thread', 'button', 'zipper', 'accessory', 'other')),
  quantity DECIMAL(10,2) NOT NULL DEFAULT 0,
  unit TEXT,
  cost_per_unit DECIMAL(10,2),
  reorder_level DECIMAL(10,2),
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- INDEXES FOR PERFORMANCE
-- ============================================
CREATE INDEX IF NOT EXISTS idx_customers_tailor_id ON customers(tailor_id);
CREATE INDEX IF NOT EXISTS idx_customers_user_id ON customers(user_id);
CREATE INDEX IF NOT EXISTS idx_customers_phone ON customers(phone);
CREATE INDEX IF NOT EXISTS idx_measurements_customer_id ON measurements(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_tailor_id ON orders(tailor_id);
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_delivery_date ON orders(expected_completion_date);
CREATE INDEX IF NOT EXISTS idx_jobs_customer_id ON jobs(customer_id);
CREATE INDEX IF NOT EXISTS idx_appointments_tailor_id ON appointments(tailor_id);
CREATE INDEX IF NOT EXISTS idx_appointments_customer_id ON appointments(customer_id);
CREATE INDEX IF NOT EXISTS idx_appointments_date ON appointments(appointment_date);
CREATE INDEX IF NOT EXISTS idx_payments_order_id ON payments(order_id);
CREATE INDEX IF NOT EXISTS idx_payments_tailor_id ON payments(tailor_id);
CREATE INDEX IF NOT EXISTS idx_gallery_tailor_id ON gallery_items(tailor_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);
CREATE INDEX IF NOT EXISTS idx_portfolio_tailor_id ON portfolio_items(tailor_id);
CREATE INDEX IF NOT EXISTS idx_quotes_tailor_id ON quotes(tailor_id);
CREATE INDEX IF NOT EXISTS idx_inventory_tailor_id ON inventory_items(tailor_id);

-- ============================================
-- FUNCTIONS
-- ============================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to log order status changes
CREATE OR REPLACE FUNCTION log_order_status_change()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.status IS DISTINCT FROM NEW.status THEN
    INSERT INTO order_status_history (order_id, old_status, new_status, changed_by)
    VALUES (NEW.id, OLD.status, NEW.status, auth.uid());
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to generate order numbers
CREATE OR REPLACE FUNCTION generate_order_number()
RETURNS TRIGGER AS $$
DECLARE
  year_part TEXT;
  sequence_num INTEGER;
BEGIN
  IF NEW.order_number IS NOT NULL THEN
    RETURN NEW;
  END IF;
  
  year_part := TO_CHAR(NOW(), 'YYYY');
  
  SELECT COALESCE(MAX(CAST(SUBSTRING(order_number FROM 10) AS INTEGER)), 0) + 1
  INTO sequence_num
  FROM orders
  WHERE order_number LIKE 'ORD-' || year_part || '-%';
  
  NEW.order_number := 'ORD-' || year_part || '-' || LPAD(sequence_num::TEXT, 4, '0');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to generate quote numbers
CREATE OR REPLACE FUNCTION generate_quote_number()
RETURNS TRIGGER AS $$
DECLARE
  year_part TEXT;
  sequence_num INTEGER;
BEGIN
  IF NEW.quote_number IS NOT NULL THEN
    RETURN NEW;
  END IF;
  
  year_part := TO_CHAR(NOW(), 'YYYY');
  
  SELECT COALESCE(MAX(CAST(SUBSTRING(quote_number FROM 10) AS INTEGER)), 0) + 1
  INTO sequence_num
  FROM quotes
  WHERE quote_number LIKE 'QUO-' || year_part || '-%';
  
  NEW.quote_number := 'QUO-' || year_part || '-' || LPAD(sequence_num::TEXT, 4, '0');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- TRIGGERS
-- ============================================

-- Updated_at triggers
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_measurements_updated_at BEFORE UPDATE ON measurements
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_orders_updated_at BEFORE UPDATE ON orders
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_jobs_updated_at BEFORE UPDATE ON jobs
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_appointments_updated_at BEFORE UPDATE ON appointments
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_gallery_updated_at BEFORE UPDATE ON gallery_items
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_portfolio_updated_at BEFORE UPDATE ON portfolio_items
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_quotes_updated_at BEFORE UPDATE ON quotes
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_inventory_updated_at BEFORE UPDATE ON inventory_items
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Order status tracking trigger
CREATE TRIGGER track_order_status_changes AFTER UPDATE ON orders
  FOR EACH ROW EXECUTE FUNCTION log_order_status_change();

-- Auto-generate order numbers
CREATE TRIGGER set_order_number BEFORE INSERT ON orders
  FOR EACH ROW EXECUTE FUNCTION generate_order_number();

-- Auto-generate quote numbers
CREATE TRIGGER set_quote_number BEFORE INSERT ON quotes
  FOR EACH ROW EXECUTE FUNCTION generate_quote_number();

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE measurements ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE jobs ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_status_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE gallery_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE portfolio_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE quotes ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory_items ENABLE ROW LEVEL SECURITY;

-- Profiles: Users can read/update their own profile
CREATE POLICY "Users can view own profile" ON profiles FOR SELECT 
  USING (auth.uid() = id);
  
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE 
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON profiles FOR INSERT 
  WITH CHECK (auth.uid() = id);

-- Customers: Tailors can manage, customers can view their own
CREATE POLICY "Tailors can view their customers" ON customers FOR SELECT 
  USING (
    tailor_id = auth.uid() OR 
    user_id = auth.uid()
  );

CREATE POLICY "Tailors can insert customers" ON customers FOR INSERT 
  WITH CHECK (tailor_id = auth.uid() OR tailor_id IS NULL);

CREATE POLICY "Tailors can update their customers" ON customers FOR UPDATE 
  USING (tailor_id = auth.uid() OR user_id = auth.uid());

CREATE POLICY "Tailors can delete their customers" ON customers FOR DELETE 
  USING (tailor_id = auth.uid());

-- Measurements: Tailors can manage
CREATE POLICY "Tailors can view measurements" ON measurements FOR SELECT 
  USING (
    customer_id IN (SELECT id FROM customers WHERE tailor_id = auth.uid()) OR
    customer_id IN (SELECT id FROM customers WHERE user_id = auth.uid())
  );

CREATE POLICY "Tailors can insert measurements" ON measurements FOR INSERT 
  WITH CHECK (
    customer_id IN (SELECT id FROM customers WHERE tailor_id = auth.uid())
  );

CREATE POLICY "Tailors can update measurements" ON measurements FOR UPDATE 
  USING (
    customer_id IN (SELECT id FROM customers WHERE tailor_id = auth.uid())
  );

CREATE POLICY "Tailors can delete measurements" ON measurements FOR DELETE 
  USING (
    customer_id IN (SELECT id FROM customers WHERE tailor_id = auth.uid())
  );

-- Orders: Tailors and customers can view their orders
CREATE POLICY "Tailors can view their orders" ON orders FOR SELECT 
  USING (
    tailor_id = auth.uid() OR
    customer_id IN (SELECT id FROM customers WHERE user_id = auth.uid())
  );

CREATE POLICY "Tailors can insert orders" ON orders FOR INSERT 
  WITH CHECK (tailor_id = auth.uid() OR tailor_id IS NULL);

CREATE POLICY "Tailors can update orders" ON orders FOR UPDATE 
  USING (tailor_id = auth.uid() OR tailor_id IS NULL);

CREATE POLICY "Tailors can delete orders" ON orders FOR DELETE 
  USING (tailor_id = auth.uid() OR tailor_id IS NULL);

-- Jobs (legacy): Similar to orders
CREATE POLICY "Users can view their jobs" ON jobs FOR SELECT 
  USING (
    customer_id IN (SELECT id FROM customers WHERE tailor_id = auth.uid()) OR
    customer_id IN (SELECT id FROM customers WHERE user_id = auth.uid())
  );

CREATE POLICY "Users can insert jobs" ON jobs FOR INSERT 
  WITH CHECK (true);

CREATE POLICY "Users can update jobs" ON jobs FOR UPDATE 
  USING (true);

CREATE POLICY "Users can delete jobs" ON jobs FOR DELETE 
  USING (true);

-- Appointments: Both parties can view
CREATE POLICY "Users can view their appointments" ON appointments FOR SELECT 
  USING (
    tailor_id = auth.uid() OR 
    customer_id IN (SELECT id FROM customers WHERE user_id = auth.uid())
  );

CREATE POLICY "Tailors can manage appointments" ON appointments FOR ALL 
  USING (tailor_id = auth.uid() OR tailor_id IS NULL);

-- Payments: Tailors can manage, customers can view
CREATE POLICY "Tailors can manage payments" ON payments FOR ALL 
  USING (
    tailor_id = auth.uid() OR 
    tailor_id IS NULL OR
    customer_id IN (SELECT id FROM customers WHERE user_id = auth.uid())
  );

-- Gallery: Tailors can manage their own
CREATE POLICY "Tailors can view their gallery" ON gallery_items FOR SELECT 
  USING (tailor_id = auth.uid() OR tailor_id IS NULL);

CREATE POLICY "Tailors can insert gallery" ON gallery_items FOR INSERT 
  WITH CHECK (tailor_id = auth.uid() OR tailor_id IS NULL);

CREATE POLICY "Tailors can update gallery" ON gallery_items FOR UPDATE 
  USING (tailor_id = auth.uid() OR tailor_id IS NULL);

CREATE POLICY "Tailors can delete gallery" ON gallery_items FOR DELETE 
  USING (tailor_id = auth.uid() OR tailor_id IS NULL);

-- Portfolio: Public read, tailor write
CREATE POLICY "Anyone can view public portfolio" ON portfolio_items FOR SELECT 
  USING (is_public = true OR tailor_id = auth.uid() OR tailor_id IS NULL);

CREATE POLICY "Tailors can manage portfolio" ON portfolio_items FOR ALL 
  USING (tailor_id = auth.uid() OR tailor_id IS NULL);

-- Notifications: Users can view their own
CREATE POLICY "Users can view own notifications" ON notifications FOR SELECT 
  USING (user_id = auth.uid());

CREATE POLICY "Users can update own notifications" ON notifications FOR UPDATE 
  USING (user_id = auth.uid());

CREATE POLICY "System can insert notifications" ON notifications FOR INSERT 
  WITH CHECK (true);

-- Quotes: Tailors and customers can view
CREATE POLICY "Tailors can manage quotes" ON quotes FOR ALL 
  USING (
    tailor_id = auth.uid() OR 
    tailor_id IS NULL OR
    customer_id IN (SELECT id FROM customers WHERE user_id = auth.uid())
  );

-- Inventory: Tailors only
CREATE POLICY "Tailors can manage inventory" ON inventory_items FOR ALL 
  USING (tailor_id = auth.uid() OR tailor_id IS NULL);

-- ============================================
-- STORAGE BUCKETS (Run these in Supabase Dashboard > Storage)
-- ============================================

-- Create storage buckets:
-- 1. gallery (for gallery images)
-- 2. portfolio (for portfolio images)
-- 3. profiles (for profile pictures)
-- 4. orders (for order images)

-- You'll need to set up these buckets manually in Supabase Dashboard
-- and configure their policies for public/private access

-- ============================================
-- COMPLETED!
-- ============================================
-- Schema creation complete!
-- Next steps:
-- 1. Create storage buckets in Supabase Dashboard
-- 2. Test the schema with sample data
-- 3. Begin Phase 2 of implementation from IMPLEMENTATION_TASK_GUIDE.md
