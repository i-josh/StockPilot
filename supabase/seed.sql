-- StockPilot demo seed data
--
-- All data below is synthetic. Customer names, phone numbers and e-mail
-- addresses are fictional; e-mails use the reserved example.com domain.
--
-- Usage:
--   1. Create the demo user (see README "Seed data"), e.g. demo@stockpilot.test.
--   2. Run this file. If the user exists, the demo business is created for it.
--   3. Or later run: select private.seed_demo_business('demo@stockpilot.test');

create or replace function private.seed_demo_business(p_email text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid;
  v_business_id uuid;
  v_sale_count integer := 150;
  v_days integer := 45;
  v_i integer;
  v_j integer;
  v_item_count integer;
  v_items jsonb;
  v_product record;
  v_customer_id uuid;
  v_created_at timestamptz;
  v_payment text;
  v_total numeric;
  v_discount numeric;
  v_sale_id uuid;
begin
  select id into v_user_id from auth.users where email = lower(p_email);
  if v_user_id is null then
    raise exception 'Demo user % does not exist. Create it first.', p_email;
  end if;

  if exists (select 1 from public.business_members where user_id = v_user_id) then
    raise notice 'User % already belongs to a business. Skipping seed.', p_email;
    select business_id into v_business_id from public.business_members where user_id = v_user_id limit 1;
    return v_business_id;
  end if;

  perform setseed(0.42);

  update public.profiles
  set full_name = 'Ada Okafor', phone = '+234 800 000 0000'
  where id = v_user_id;

  insert into public.businesses (name, currency_code, timezone, phone, email, address, created_by, created_at)
  values ('Ada''s Mart', 'NGN', 'Africa/Lagos', '+234 800 000 0100', 'hello@adasmart.example.com',
          '14 Admiralty Way, Lekki Phase 1, Lagos', v_user_id, now() - interval '60 days')
  returning id into v_business_id;

  insert into public.business_members (business_id, user_id, role)
  values (v_business_id, v_user_id, 'owner');

  -- Categories ----------------------------------------------------------------
  insert into public.categories (business_id, name, description, created_by)
  select v_business_id, c.name, c.description, v_user_id
  from (values
    ('Beverages', 'Soft drinks, juices, water, tea and coffee'),
    ('Groceries & Staples', 'Rice, pasta, noodles, oils and seasonings'),
    ('Dairy & Breakfast', 'Milk, beverages, cereals and spreads'),
    ('Snacks & Confectionery', 'Biscuits, chips, sweets and chocolates'),
    ('Personal Care', 'Soaps, oral care, skin care and hygiene'),
    ('Household & Cleaning', 'Detergents, disinfectants and home care'),
    ('Baby Care', 'Diapers, baby food and baby toiletries'),
    ('Phones & Accessories', 'Chargers, cables, power banks and airtime'),
    ('Stationery', 'Books, pens, paper and school supplies'),
    ('Bakery', 'Fresh bread and baked goods')
  ) as c(name, description);

  -- Suppliers -----------------------------------------------------------------
  insert into public.suppliers (business_id, name, contact_person, phone, email, address, notes, created_by)
  select v_business_id, s.name, s.contact, s.phone, s.email, s.address, s.notes, v_user_id
  from (values
    ('Adeyemi & Sons Distributors', 'Tunde Adeyemi', '+234 801 000 1001', 'orders@adeyemi.example.com', '12 Ojuelegba Road, Surulere, Lagos', 'Beverages distributor. Delivers Tuesdays and Fridays.'),
    ('Kano Grains Wholesale', 'Musa Abdullahi', '+234 802 000 1002', 'sales@kanograins.example.com', 'Dawanau Market, Kano', 'Rice, beans and grains. Minimum order 20 bags.'),
    ('Eko Dairy Supplies', 'Bisi Lawal', '+234 803 000 1003', 'bisi@ekodairy.example.com', '4 Industrial Avenue, Ikeja, Lagos', 'Dairy and breakfast products.'),
    ('Sweet Tooth Trading Co.', 'Chinedu Eze', '+234 804 000 1004', 'chinedu@sweettooth.example.com', '22 Aba Road, Port Harcourt', 'Biscuits, sweets and snacks.'),
    ('Glow Personal Care Ltd', 'Funke Bello', '+234 805 000 1005', 'funke@glowcare.example.com', '7 Allen Avenue, Ikeja, Lagos', 'Soaps and toiletries. 30-day credit terms.'),
    ('CleanHome Distribution', 'Emeka Nwosu', '+234 806 000 1006', 'emeka@cleanhome.example.com', '19 Trade Fair Complex, Ojo, Lagos', 'Detergents and household cleaning.'),
    ('Little Steps Baby Supplies', 'Halima Yusuf', '+234 807 000 1007', 'halima@littlesteps.example.com', '3 Wuse Market Road, Abuja', 'Baby care products.'),
    ('Volt Gadgets Hub', 'Kelechi Obi', '+234 808 000 1008', 'kelechi@voltgadgets.example.com', 'Computer Village, Ikeja, Lagos', 'Phone accessories and recharge cards.'),
    ('Scholars Stationery Mart', 'Grace Ojo', '+234 809 000 1009', 'grace@scholars.example.com', '10 Ibadan Road, Ibadan', 'School and office stationery.'),
    ('Golden Crust Bakery', 'Samuel Ade', '+234 810 000 1010', 'samuel@goldencrust.example.com', '5 Agege Motor Road, Agege, Lagos', 'Daily bread delivery at 6am.'),
    ('Lagos Central Wholesale', 'Ngozi Okeke', '+234 811 000 1011', 'ngozi@lagoscentral.example.com', 'Idumota Market, Lagos Island', 'General groceries backup supplier.'),
    ('Northern Star Foods', 'Ibrahim Sani', '+234 812 000 1012', 'ibrahim@northernstar.example.com', '8 Ahmadu Bello Way, Kaduna', 'Oils, sugar and seasonings.')
  ) as s(name, contact, phone, email, address, notes);

  -- Customers -----------------------------------------------------------------
  insert into public.customers (business_id, full_name, phone, email, address, created_by)
  select v_business_id, c.name,
         '+234 70' || (c.n % 10)::text || ' 555 ' || lpad((1000 + c.n)::text, 4, '0'),
         case when c.n % 3 = 0 then null
              else lower(replace(c.name, ' ', '.')) || '@example.com' end,
         c.address, v_user_id
  from (values
    (1, 'Chiamaka Obi', 'Lekki Phase 1, Lagos'), (2, 'Oluwaseun Adebayo', 'Ikeja GRA, Lagos'),
    (3, 'Ifeanyi Nwachukwu', 'Ajah, Lagos'), (4, 'Aisha Mohammed', 'Victoria Island, Lagos'),
    (5, 'Babatunde Ogunleye', 'Yaba, Lagos'), (6, 'Ngozi Eze', 'Surulere, Lagos'),
    (7, 'Emeka Okonkwo', 'Ikoyi, Lagos'), (8, 'Fatima Bello', 'Gbagada, Lagos'),
    (9, 'Tolulope Adeyemi', 'Magodo, Lagos'), (10, 'Uchenna Ibe', 'Festac Town, Lagos'),
    (11, 'Zainab Sule', 'Lekki Phase 1, Lagos'), (12, 'Kayode Fashola', 'Ogba, Lagos'),
    (13, 'Adaeze Nnamdi', 'Chevron, Lekki'), (14, 'Yusuf Garba', 'Ilupeju, Lagos'),
    (15, 'Folake Ajayi', 'Ikota, Lekki'), (16, 'Chukwuemeka Agu', 'Sangotedo, Lagos'),
    (17, 'Hauwa Danjuma', 'Oniru, Lagos'), (18, 'Segun Olatunji', 'Maryland, Lagos'),
    (19, 'Nkechi Umeh', 'Osapa London, Lekki'), (20, 'Abdullahi Musa', 'Agungi, Lekki'),
    (21, 'Temitope Oyelaran', 'Ikate, Lekki'), (22, 'Obinna Chukwu', 'Jakande, Lekki'),
    (23, 'Amina Lawal', 'Victoria Island, Lagos'), (24, 'Damilola Akinola', 'Ajah, Lagos'),
    (25, 'Kelechi Onyeka', 'Lekki Phase 2, Lagos'), (26, 'Halima Abubakar', 'Ikoyi, Lagos'),
    (27, 'Olumide Bakare', 'Badore, Ajah'), (28, 'Chidinma Okafor', 'Awoyaya, Lagos'),
    (29, 'Ibrahim Aliyu', 'Ilasan, Lekki'), (30, 'Funmilayo Adesina', 'Idado, Lekki'),
    (31, 'Ikechukwu Madu', 'Igbo Efon, Lekki'), (32, 'Blessing Etim', 'Abraham Adesanya, Ajah')
  ) as c(n, name, address);

  -- Products ------------------------------------------------------------------
  insert into public.products (
    business_id, category_id, supplier_id, name, sku, barcode, unit,
    cost_price, selling_price, stock_quantity, low_stock_threshold, status, created_by, created_at
  )
  select v_business_id, cat.id, sup.id, p.name, p.sku,
         case when right(p.sku, 1)::integer % 3 = 0 then null
              else '615' || lpad((abs(hashtext(p.sku)) % 10000000000)::text, 10, '0') end,
         p.unit, p.cost, p.price, p.stock, p.threshold, 'active', v_user_id, now() - interval '50 days'
  from (values
    -- Beverages
    ('BEV-001', 'Coca-Cola 50cl PET', 'Beverages', 'Adeyemi & Sons Distributors', 'bottle', 280, 350, 180, 24),
    ('BEV-002', 'Fanta Orange 50cl PET', 'Beverages', 'Adeyemi & Sons Distributors', 'bottle', 280, 350, 150, 24),
    ('BEV-003', 'Sprite 50cl PET', 'Beverages', 'Adeyemi & Sons Distributors', 'bottle', 280, 350, 140, 24),
    ('BEV-004', 'Pepsi 50cl PET', 'Beverages', 'Adeyemi & Sons Distributors', 'bottle', 260, 330, 120, 24),
    ('BEV-005', 'Malta Guinness 33cl Can', 'Beverages', 'Adeyemi & Sons Distributors', 'can', 520, 650, 96, 24),
    ('BEV-006', 'Maltina 33cl Can', 'Beverages', 'Adeyemi & Sons Distributors', 'can', 500, 620, 96, 24),
    ('BEV-007', 'Hollandia Yoghurt Strawberry 1L', 'Beverages', 'Eko Dairy Supplies', 'pack', 2100, 2600, 40, 8),
    ('BEV-008', 'Chivita 100% Orange Juice 1L', 'Beverages', 'Adeyemi & Sons Distributors', 'pack', 2300, 2850, 36, 8),
    ('BEV-009', 'Five Alive Pulpy Orange 1L', 'Beverages', 'Adeyemi & Sons Distributors', 'pack', 1800, 2250, 36, 8),
    ('BEV-010', 'Eva Table Water 75cl', 'Beverages', 'Adeyemi & Sons Distributors', 'bottle', 180, 250, 240, 36),
    ('BEV-011', 'Nestle Pure Life Water 75cl', 'Beverages', 'Adeyemi & Sons Distributors', 'bottle', 170, 230, 240, 36),
    ('BEV-012', 'Lipton Yellow Label Tea 50 Bags', 'Beverages', 'Lagos Central Wholesale', 'pack', 1650, 2100, 30, 6),
    ('BEV-013', 'Nescafe Classic Coffee 50g', 'Beverages', 'Lagos Central Wholesale', 'jar', 2400, 3000, 24, 6),
    ('BEV-014', 'Bigi Cola 60cl', 'Beverages', 'Adeyemi & Sons Distributors', 'bottle', 220, 300, 120, 24),
    -- Groceries & Staples
    ('GRC-001', 'Mama Gold Rice 5kg', 'Groceries & Staples', 'Kano Grains Wholesale', 'bag', 11500, 13500, 40, 8),
    ('GRC-002', 'Royal Stallion Rice 10kg', 'Groceries & Staples', 'Kano Grains Wholesale', 'bag', 22000, 25500, 25, 5),
    ('GRC-003', 'Dangote Spaghetti 500g', 'Groceries & Staples', 'Lagos Central Wholesale', 'pack', 950, 1200, 120, 20),
    ('GRC-004', 'Golden Penny Spaghetti 500g', 'Groceries & Staples', 'Lagos Central Wholesale', 'pack', 1000, 1250, 120, 20),
    ('GRC-005', 'Indomie Chicken Noodles 70g', 'Groceries & Staples', 'Lagos Central Wholesale', 'pack', 240, 300, 400, 60),
    ('GRC-006', 'Indomie Hungry Man Onion Chicken 120g', 'Groceries & Staples', 'Lagos Central Wholesale', 'pack', 380, 480, 200, 40),
    ('GRC-007', 'Honeywell Semolina 1kg', 'Groceries & Staples', 'Northern Star Foods', 'pack', 1900, 2350, 50, 10),
    ('GRC-008', 'Golden Penny Semovita 2kg', 'Groceries & Staples', 'Northern Star Foods', 'pack', 3600, 4400, 40, 8),
    ('GRC-009', 'Dangote Granulated Sugar 500g', 'Groceries & Staples', 'Northern Star Foods', 'pack', 1100, 1400, 80, 15),
    ('GRC-010', 'Dangote Refined Salt 500g', 'Groceries & Staples', 'Northern Star Foods', 'pack', 350, 450, 80, 15),
    ('GRC-011', 'Power Oil Vegetable Oil 1L', 'Groceries & Staples', 'Northern Star Foods', 'bottle', 2900, 3500, 48, 10),
    ('GRC-012', 'Kings Vegetable Oil 3L', 'Groceries & Staples', 'Northern Star Foods', 'bottle', 8200, 9800, 24, 5),
    ('GRC-013', 'Gino Tomato Paste 70g Sachet', 'Groceries & Staples', 'Lagos Central Wholesale', 'sachet', 160, 220, 300, 50),
    ('GRC-014', 'Knorr Chicken Cubes (50 cubes)', 'Groceries & Staples', 'Northern Star Foods', 'pack', 1450, 1800, 60, 10),
    ('GRC-015', 'Ijebu Garri 2kg', 'Groceries & Staples', 'Kano Grains Wholesale', 'bag', 2200, 2800, 40, 8),
    ('GRC-016', 'Honey Beans (Oloyin) 1kg', 'Groceries & Staples', 'Kano Grains Wholesale', 'bag', 2300, 2900, 40, 8),
    -- Dairy & Breakfast
    ('DRY-001', 'Peak Evaporated Milk 160g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'tin', 520, 650, 144, 24),
    ('DRY-002', 'Peak Full Cream Milk Powder 400g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'tin', 4300, 5200, 36, 8),
    ('DRY-003', 'Dano Cool Cow Milk 360g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'pack', 2600, 3200, 40, 8),
    ('DRY-004', 'Three Crowns Milk Refill 350g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'pack', 2400, 2950, 36, 8),
    ('DRY-005', 'Milo Refill 400g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'pack', 3300, 4000, 48, 10),
    ('DRY-006', 'Cadbury Bournvita 500g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'jar', 3900, 4700, 36, 8),
    ('DRY-007', 'Golden Morn 900g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'pack', 3800, 4600, 30, 6),
    ('DRY-008', 'Nasco Cornflakes 350g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'pack', 2100, 2600, 30, 6),
    ('DRY-009', 'Kellogg''s Corn Flakes 500g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'pack', 3700, 4500, 24, 6),
    ('DRY-010', 'Quaker Oats 500g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'tin', 2900, 3500, 24, 6),
    ('DRY-011', 'Blue Band Margarine 450g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'tub', 2200, 2700, 30, 6),
    ('DRY-012', 'Cowbell Milk Powder 380g', 'Dairy & Breakfast', 'Eko Dairy Supplies', 'pack', 2300, 2850, 36, 8),
    -- Snacks & Confectionery
    ('SNK-001', 'Gala Sausage Roll', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'piece', 180, 250, 120, 24),
    ('SNK-002', 'Beloxxi Cream Crackers', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'pack', 130, 200, 150, 30),
    ('SNK-003', 'McVitie''s Digestive 400g', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'pack', 2400, 3000, 30, 6),
    ('SNK-004', 'Pringles Original 165g', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'can', 3400, 4200, 24, 6),
    ('SNK-005', 'Crunchy Plantain Chips 100g', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'pack', 450, 650, 80, 15),
    ('SNK-006', 'Cabin Biscuit', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'pack', 160, 220, 120, 24),
    ('SNK-007', 'Yale Chocolate Cookies', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'pack', 90, 150, 150, 30),
    ('SNK-008', 'Tom Tom Strong Sweets (50 pcs)', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'pack', 1100, 1400, 40, 8),
    ('SNK-009', 'Kit Kat 4 Finger 41.5g', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'piece', 650, 850, 60, 12),
    ('SNK-010', 'Homemade Chin Chin 250g', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'pack', 900, 1300, 50, 10),
    ('SNK-011', 'Haribo Goldbears 160g', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'pack', 1900, 2400, 24, 6),
    ('SNK-012', 'Cadbury Dairy Milk 80g', 'Snacks & Confectionery', 'Sweet Tooth Trading Co.', 'bar', 1700, 2200, 30, 6),
    -- Personal Care
    ('PRC-001', 'Dettol Original Soap 175g', 'Personal Care', 'Glow Personal Care Ltd', 'bar', 850, 1100, 72, 12),
    ('PRC-002', 'Joy Beauty Soap 140g', 'Personal Care', 'Glow Personal Care Ltd', 'bar', 400, 550, 72, 12),
    ('PRC-003', 'Lux Soft Touch Soap 175g', 'Personal Care', 'Glow Personal Care Ltd', 'bar', 600, 800, 60, 12),
    ('PRC-004', 'Close-Up Toothpaste 140g', 'Personal Care', 'Glow Personal Care Ltd', 'tube', 1100, 1400, 60, 12),
    ('PRC-005', 'Oral-B Toothbrush Medium', 'Personal Care', 'Glow Personal Care Ltd', 'piece', 650, 900, 48, 10),
    ('PRC-006', 'Pepsodent Toothpaste 140g', 'Personal Care', 'Glow Personal Care Ltd', 'tube', 950, 1250, 48, 10),
    ('PRC-007', 'Nivea Body Lotion 400ml', 'Personal Care', 'Glow Personal Care Ltd', 'bottle', 4800, 5800, 20, 5),
    ('PRC-008', 'Vaseline Blue Seal Jelly 250ml', 'Personal Care', 'Glow Personal Care Ltd', 'jar', 2200, 2700, 30, 6),
    ('PRC-009', 'Dove Roll-On Deodorant 50ml', 'Personal Care', 'Glow Personal Care Ltd', 'piece', 2600, 3200, 24, 6),
    ('PRC-010', 'Always Ultra Sanitary Pads (8)', 'Personal Care', 'Glow Personal Care Ltd', 'pack', 1300, 1700, 40, 8),
    ('PRC-011', 'Rexona Men Roll-On 50ml', 'Personal Care', 'Glow Personal Care Ltd', 'piece', 2300, 2900, 24, 6),
    ('PRC-012', 'Venus Cocoa Butter Lotion 400ml', 'Personal Care', 'Glow Personal Care Ltd', 'bottle', 3600, 4400, 20, 5),
    -- Household & Cleaning
    ('HSE-001', 'Hypo Bleach 1L', 'Household & Cleaning', 'CleanHome Distribution', 'bottle', 1150, 1500, 40, 8),
    ('HSE-002', 'Morning Fresh Dishwash 400ml', 'Household & Cleaning', 'CleanHome Distribution', 'bottle', 1300, 1700, 40, 8),
    ('HSE-003', 'Ariel Detergent 900g', 'Household & Cleaning', 'CleanHome Distribution', 'pack', 3100, 3800, 30, 6),
    ('HSE-004', 'Omo Multi-Active Detergent 850g', 'Household & Cleaning', 'CleanHome Distribution', 'pack', 2500, 3100, 30, 6),
    ('HSE-005', 'Viva Plus Detergent 900g', 'Household & Cleaning', 'CleanHome Distribution', 'pack', 2100, 2650, 30, 6),
    ('HSE-006', 'Harpic Toilet Cleaner 500ml', 'Household & Cleaning', 'CleanHome Distribution', 'bottle', 1900, 2400, 24, 6),
    ('HSE-007', 'Mortein Insecticide 600ml', 'Household & Cleaning', 'CleanHome Distribution', 'can', 3300, 4000, 20, 5),
    ('HSE-008', 'Sunlight Dishwashing Liquid 400ml', 'Household & Cleaning', 'CleanHome Distribution', 'bottle', 1100, 1450, 30, 6),
    ('HSE-009', 'Air Freshener Lavender 300ml', 'Household & Cleaning', 'CleanHome Distribution', 'can', 1800, 2300, 20, 5),
    ('HSE-010', 'Duracell AA Batteries (2)', 'Household & Cleaning', 'Volt Gadgets Hub', 'pack', 1300, 1700, 40, 8),
    ('HSE-011', 'Rose Plus Toilet Tissue (10 rolls)', 'Household & Cleaning', 'CleanHome Distribution', 'pack', 3300, 4000, 30, 6),
    ('HSE-012', 'Dettol Antiseptic Liquid 500ml', 'Household & Cleaning', 'CleanHome Distribution', 'bottle', 3900, 4700, 20, 5),
    -- Baby Care
    ('BBY-001', 'Pampers Premium Care Size 3 (30)', 'Baby Care', 'Little Steps Baby Supplies', 'pack', 10500, 12500, 18, 4),
    ('BBY-002', 'Huggies Dry Comfort Size 4 (34)', 'Baby Care', 'Little Steps Baby Supplies', 'pack', 9800, 11800, 18, 4),
    ('BBY-003', 'Molfix Diapers Size 4 (32)', 'Baby Care', 'Little Steps Baby Supplies', 'pack', 7600, 9200, 20, 4),
    ('BBY-004', 'Cerelac Wheat 400g', 'Baby Care', 'Little Steps Baby Supplies', 'pack', 4200, 5100, 24, 6),
    ('BBY-005', 'NAN Optipro 1 Infant Formula 400g', 'Baby Care', 'Little Steps Baby Supplies', 'tin', 13500, 15800, 12, 3),
    ('BBY-006', 'SMA Gold 1 Infant Formula 400g', 'Baby Care', 'Little Steps Baby Supplies', 'tin', 12800, 15000, 12, 3),
    ('BBY-007', 'Johnson''s Baby Oil 200ml', 'Baby Care', 'Little Steps Baby Supplies', 'bottle', 2700, 3300, 20, 5),
    ('BBY-008', 'Johnson''s Baby Powder 200g', 'Baby Care', 'Little Steps Baby Supplies', 'bottle', 2100, 2600, 20, 5),
    ('BBY-009', 'Huggies Baby Wipes (56)', 'Baby Care', 'Little Steps Baby Supplies', 'pack', 1900, 2400, 30, 6),
    ('BBY-010', 'Similac Gain Plus 400g', 'Baby Care', 'Little Steps Baby Supplies', 'tin', 12000, 14200, 10, 3),
    -- Phones & Accessories
    ('PHN-001', 'Oraimo Power Bank 10000mAh', 'Phones & Accessories', 'Volt Gadgets Hub', 'piece', 11500, 14500, 15, 3),
    ('PHN-002', 'Oraimo FreePods Lite Earbuds', 'Phones & Accessories', 'Volt Gadgets Hub', 'piece', 14000, 17500, 12, 3),
    ('PHN-003', 'Oraimo Type-C Cable 1m', 'Phones & Accessories', 'Volt Gadgets Hub', 'piece', 1600, 2500, 40, 8),
    ('PHN-004', 'Oraimo 20W Fast Charger', 'Phones & Accessories', 'Volt Gadgets Hub', 'piece', 4800, 6500, 20, 5),
    ('PHN-005', 'Samsung 25W Travel Adapter', 'Phones & Accessories', 'Volt Gadgets Hub', 'piece', 9500, 12000, 10, 3),
    ('PHN-006', 'Lightning to USB-C Cable 1m', 'Phones & Accessories', 'Volt Gadgets Hub', 'piece', 2800, 4000, 20, 5),
    ('PHN-007', 'MTN Recharge Card N1,000', 'Phones & Accessories', 'Volt Gadgets Hub', 'card', 970, 1000, 100, 20),
    ('PHN-008', 'Airtel Recharge Card N500', 'Phones & Accessories', 'Volt Gadgets Hub', 'card', 485, 500, 100, 20),
    ('PHN-009', 'Tempered Glass Screen Protector', 'Phones & Accessories', 'Volt Gadgets Hub', 'piece', 600, 1500, 50, 10),
    ('PHN-010', 'SanDisk microSD 64GB', 'Phones & Accessories', 'Volt Gadgets Hub', 'piece', 5200, 6800, 15, 3),
    ('PHN-011', 'Glo Recharge Card N1,000', 'Phones & Accessories', 'Volt Gadgets Hub', 'card', 970, 1000, 80, 20),
    ('PHN-012', 'Itel Wired Earphones', 'Phones & Accessories', 'Volt Gadgets Hub', 'piece', 900, 1500, 30, 6),
    -- Stationery
    ('STN-001', 'BIC Cristal Pens (10)', 'Stationery', 'Scholars Stationery Mart', 'pack', 1600, 2100, 30, 6),
    ('STN-002', '2A Exercise Book 60 Leaves', 'Stationery', 'Scholars Stationery Mart', 'piece', 250, 350, 150, 30),
    ('STN-003', 'A4 Copier Paper (500 sheets)', 'Stationery', 'Scholars Stationery Mart', 'ream', 6200, 7500, 20, 5),
    ('STN-004', 'HB Pencils (12)', 'Stationery', 'Scholars Stationery Mart', 'pack', 900, 1300, 30, 6),
    ('STN-005', 'Mini Stapler with Pins', 'Stationery', 'Scholars Stationery Mart', 'piece', 1400, 2000, 12, 3),
    ('STN-006', 'Brown Envelopes A4 (10)', 'Stationery', 'Scholars Stationery Mart', 'pack', 700, 1000, 25, 5),
    ('STN-007', 'Mathematical Set', 'Stationery', 'Scholars Stationery Mart', 'piece', 1300, 1800, 20, 5),
    ('STN-008', 'Scientific Calculator fx-991', 'Stationery', 'Scholars Stationery Mart', 'piece', 9800, 12500, 8, 2),
    -- Bakery
    ('BKR-001', 'Agege Bread Large Loaf', 'Bakery', 'Golden Crust Bakery', 'loaf', 1100, 1400, 60, 12),
    ('BKR-002', 'Butterscotch Sliced Bread', 'Bakery', 'Golden Crust Bakery', 'loaf', 1500, 1900, 40, 8),
    ('BKR-003', 'Wheat Bread Sliced', 'Bakery', 'Golden Crust Bakery', 'loaf', 1700, 2200, 30, 6),
    ('BKR-004', 'Meat Pie', 'Bakery', 'Golden Crust Bakery', 'piece', 600, 900, 40, 10),
    ('BKR-005', 'Coconut Bread', 'Bakery', 'Golden Crust Bakery', 'loaf', 1400, 1800, 30, 6),
    ('BKR-006', 'Doughnut (Glazed)', 'Bakery', 'Golden Crust Bakery', 'piece', 350, 500, 50, 10)
  ) as p(sku, name, category, supplier, unit, cost, price, stock, threshold)
  join public.categories cat on cat.business_id = v_business_id and cat.name = p.category
  join public.suppliers sup on sup.business_id = v_business_id and sup.name = p.supplier;

  -- Mid-period restocks -------------------------------------------------------
  for v_product in
    select id from public.products
    where business_id = v_business_id and stock_quantity >= 100
    order by sku
  loop
    perform private.apply_stock_change(
      v_product.id, 60, 'stock_in', 'Supplier delivery', 'Weekly restock',
      null, v_user_id, now() - interval '25 days'
    );
  end loop;

  -- Historical sales ----------------------------------------------------------
  for v_i in 1..v_sale_count loop
    v_created_at := date_trunc('day', now() - ((v_days - (v_i * v_days / v_sale_count)) || ' days')::interval)
      + interval '8 hours' + (random() * interval '12 hours');
    if v_created_at > now() then
      v_created_at := now() - (random() * interval '2 hours');
    end if;

    v_item_count := 1 + floor(random() * 4)::integer;
    v_items := '[]'::jsonb;
    v_total := 0;

    for v_j in 1..v_item_count loop
      select id, selling_price,
             least(1 + floor(random() * 3)::integer, stock_quantity) as qty
      into v_product
      from public.products
      where business_id = v_business_id
        and stock_quantity >= 6
        and not (v_items @> jsonb_build_array(jsonb_build_object('product_id', id)))
      order by random()
      limit 1;

      exit when not found;

      v_items := v_items || jsonb_build_array(jsonb_build_object('product_id', v_product.id, 'quantity', v_product.qty));
      v_total := v_total + v_product.selling_price * v_product.qty;
    end loop;

    continue when jsonb_array_length(v_items) = 0;

    v_customer_id := null;
    if random() < 0.6 then
      select id into v_customer_id from public.customers
      where business_id = v_business_id order by random() limit 1;
    end if;

    v_payment := case when random() < 0.65 then 'cash' else 'bank_transfer' end;
    v_discount := case when random() < 0.1 then round(v_total * 0.05, 0) else 0 end;

    v_sale_id := private.record_sale(
      v_business_id, v_user_id, v_items, v_payment, v_customer_id, v_discount,
      case when v_payment = 'cash' then ceil((v_total - v_discount) / 500.0) * 500 else null end,
      null, v_created_at
    );
  end loop;

  -- Low-stock and out-of-stock situations -------------------------------------
  for v_product in
    select id, stock_quantity from public.products
    where business_id = v_business_id
      and sku in ('BBY-005', 'PHN-005', 'STN-008', 'SNK-011', 'PRC-007', 'HSE-007')
  loop
    if v_product.stock_quantity > 0 then
      perform private.apply_stock_change(
        v_product.id, -v_product.stock_quantity, 'stock_out', 'Damaged / expired',
        'Removed during shelf check', null, v_user_id, now() - interval '2 days'
      );
    end if;
  end loop;

  for v_product in
    select id, stock_quantity, low_stock_threshold from public.products
    where business_id = v_business_id
      and sku in ('BEV-013', 'GRC-002', 'DRY-009', 'BBY-001', 'PHN-002', 'HSE-003', 'STN-003', 'BKR-003', 'DRY-002')
  loop
    if v_product.stock_quantity > greatest(v_product.low_stock_threshold - 1, 1) then
      perform private.apply_stock_change(
        v_product.id, -(v_product.stock_quantity - greatest(v_product.low_stock_threshold - 1, 1)),
        'adjustment', 'Stock count correction', 'Variance found during cycle count',
        null, v_user_id, now() - interval '1 day'
      );
    end if;
  end loop;

  return v_business_id;
end;
$$;

revoke all on function private.seed_demo_business(text) from public, anon, authenticated;

do $$
begin
  if exists (select 1 from auth.users where email = 'demo@stockpilot.test') then
    perform private.seed_demo_business('demo@stockpilot.test');
    raise notice 'Demo business seeded for demo@stockpilot.test';
  else
    raise notice 'Demo user demo@stockpilot.test not found. Create it, then run: select private.seed_demo_business(''demo@stockpilot.test'');';
  end if;
end;
$$;
