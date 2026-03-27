-- ==============================================================================
-- CORRECTED SUPABASE SCHEMA FOR E-COMMERCE FLUTTER APP
-- Warning: This script drops all tables in public schema and recreates them!
-- ==============================================================================

-- Drop existing tables to ensure clean state
DROP TABLE IF EXISTS public.notifications CASCADE;
DROP TABLE IF EXISTS public.orders CASCADE;
DROP TABLE IF EXISTS public.cart_items CASCADE;
DROP TABLE IF EXISTS public.purchase_table CASCADE;
DROP TABLE IF EXISTS public.favorite_products CASCADE;
DROP TABLE IF EXISTS public.products_table CASCADE;
DROP TABLE IF EXISTS public.categories CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;

-- 1. Create Users Table
CREATE TABLE public.users (
  id uuid REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  "firstName" text,
  "lastName" text,
  email text UNIQUE,
  role text DEFAULT 'user'::text,
  is_blocked boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their own profile." ON public.users FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can insert their own profile." ON public.users FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "Users can update their own profile." ON public.users FOR UPDATE USING (auth.uid() = id);

-- 2. Create Categories Table
CREATE TABLE public.categories (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  name text NOT NULL UNIQUE,
  image text,
  created_at timestamp with time zone DEFAULT now()
);

ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Categories are public" ON public.categories FOR SELECT USING (true);

-- 3. Create Products Table
CREATE TABLE public.products_table (
  product_id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  product_name text NOT NULL,
  price text,
  old_sale text,
  sale text,
  description text,
  category text,
  image_url text,
  created_at timestamp with time zone DEFAULT now()
);

CREATE OR REPLACE FUNCTION public.is_admin() RETURNS boolean AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.users
    WHERE id = auth.uid() AND role = 'admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

ALTER TABLE public.products_table ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Products are public" ON public.products_table FOR SELECT USING (true);
CREATE POLICY "Admins can insert products" ON public.products_table FOR INSERT WITH CHECK (public.is_admin());
CREATE POLICY "Admins can update products" ON public.products_table FOR UPDATE USING (public.is_admin());
CREATE POLICY "Admins can delete products" ON public.products_table FOR DELETE USING (public.is_admin());

-- 4. Create Favorite Products Table
CREATE TABLE public.favorite_products (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  for_user uuid REFERENCES public.users(id) ON DELETE CASCADE,
  for_product uuid REFERENCES public.products_table(product_id) ON DELETE CASCADE,
  is_favorite boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now(),
  UNIQUE(for_user, for_product)
);

ALTER TABLE public.favorite_products ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users view own favorites" ON public.favorite_products FOR SELECT USING (auth.uid() = for_user);
CREATE POLICY "Users insert own favorites" ON public.favorite_products FOR INSERT WITH CHECK (auth.uid() = for_user);
CREATE POLICY "Users delete own favorites" ON public.favorite_products FOR DELETE USING (auth.uid() = for_user);

-- 5. Create Cart Items Table
CREATE TABLE public.cart_items (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  for_user uuid REFERENCES public.users(id) ON DELETE CASCADE,
  for_product uuid REFERENCES public.products_table(product_id) ON DELETE CASCADE,
  quantity integer DEFAULT 1,
  color text,
  size text,
  created_at timestamp with time zone DEFAULT now()
);

ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users view own cart" ON public.cart_items FOR SELECT USING (auth.uid() = for_user);
CREATE POLICY "Users insert own cart" ON public.cart_items FOR INSERT WITH CHECK (auth.uid() = for_user);
CREATE POLICY "Users update own cart" ON public.cart_items FOR UPDATE USING (auth.uid() = for_user);
CREATE POLICY "Users delete own cart" ON public.cart_items FOR DELETE USING (auth.uid() = for_user);

-- 5.5 Create Purchase Table (used by frontend for product parsing)
CREATE TABLE public.purchase_table (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  for_user uuid REFERENCES public.users(id) ON DELETE CASCADE,
  for_product uuid REFERENCES public.products_table(product_id) ON DELETE CASCADE,
  is_bought boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now()
);

ALTER TABLE public.purchase_table ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users view purchases" ON public.purchase_table FOR SELECT USING (true);
CREATE POLICY "Users insert purchases" ON public.purchase_table FOR INSERT WITH CHECK (auth.uid() = for_user);

-- 6. Create Orders Table
CREATE TABLE public.orders (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid REFERENCES public.users(id) ON DELETE CASCADE,
  total_amount numeric NOT NULL,
  status text DEFAULT 'pending',
  payment_method text DEFAULT 'COD',
  payment_status text DEFAULT 'unpaid',
  payment_id text,
  address jsonb NOT NULL,
  phone text NOT NULL,
  items jsonb NOT NULL,
  created_at timestamp with time zone DEFAULT now()
);

ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users view own orders" ON public.orders FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users insert own orders" ON public.orders FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users update own orders" ON public.orders FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Admins view all orders" ON public.orders FOR SELECT USING (public.is_admin());
CREATE POLICY "Admins update all orders" ON public.orders FOR UPDATE USING (public.is_admin());

-- 7. Create Notifications Table
CREATE TABLE public.notifications (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id uuid REFERENCES public.users(id) ON DELETE CASCADE,
  title text NOT NULL,
  body text NOT NULL,
  type text DEFAULT 'info',
  order_id text,
  is_read boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now()
);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users view own notifications" ON public.notifications FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users update own notifications" ON public.notifications FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Admins insert notifications" ON public.notifications FOR INSERT WITH CHECK (public.is_admin());

-- ==============================================================================
-- STORAGE BUCKETS
-- ==============================================================================
INSERT INTO storage.buckets (id, name, public) 
VALUES ('product-images', 'product-images', true)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Public Access" ON storage.objects;
CREATE POLICY "Public Access" ON storage.objects FOR SELECT USING (bucket_id = 'product-images');

DROP POLICY IF EXISTS "Authenticated users can upload" ON storage.objects;
CREATE POLICY "Authenticated users can upload" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'product-images' AND auth.role() = 'authenticated');
