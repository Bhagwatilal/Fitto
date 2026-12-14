# Fitto Backend API - Bolt AI Master Prompt & Blueprint

> Use this exact prompt in **Bolt.new (Bolt AI)** to generate the complete production backend for the Fitto Mobile App.

---

```markdown
You are an expert Principal Backend Engineer and DevOps Architect. Build a complete, production-ready, enterprise-grade REST API backend for "Fitto" — a comprehensive health, fitness, 3D avatar gamification, nutrition, workout tracking, and fitness e-commerce platform.

## 1. TECH STACK & ARCHITECTURE
- **Runtime & Language**: Node.js (v20+) with TypeScript (strict mode enabled)
- **Framework**: Express.js with modular Clean Architecture (routes -> controllers -> services -> repositories / Prisma models)
- **ORM & Database**: Prisma ORM with PostgreSQL (default) or MySQL. Include SQLite compatibility for immediate local zero-setup dev.
- **Authentication**: JWT (JSON Web Tokens) with Access Tokens (15m expiry) and Refresh Tokens (7d expiry, stored in DB/httpOnly cookie) + bcrypt (salt rounds = 10).
- **Validation**: Zod schema validation for all request headers, params, query, and body.
- **API Documentation**: Swagger UI / OpenAPI 3.0 at `/api-docs` with complete schemas and interactive "Try it out" buttons for all endpoints.
- **Security & Utilities**:
  - `cors` (configured with flexible whitelist for web + mobile)
  - `helmet` (security headers)
  - `express-rate-limit` (DDoS & brute-force protection)
  - `morgan` (HTTP request logging)
  - `dotenv` (environment configuration)
  - `multer` (file uploads for user profile avatars and assets)
- **Deployment Ready for Hostinger**:
  - `Dockerfile` & `docker-compose.yml` (multi-stage build with PostgreSQL container)
  - `ecosystem.config.js` for PM2 process manager
  - Nginx reverse-proxy configuration template with SSL/Certbot guidelines
  - Hostinger Cloud/VPS step-by-step setup instructions

---

## 2. DATABASE SCHEMA (PRISMA SCHEMA)

Design the Prisma schema (`prisma/schema.prisma`) with full relations, foreign keys, cascade deletes, indexes, and timestamps (`createdAt`, `updatedAt`):

```prisma
datasource db {
  provider = "postgresql" // or "mysql" / "sqlite"
  url      = env("DATABASE_URL")
}

generator client {
  provider = "prisma-client-js"
}

enum Role {
  USER
  ADMIN
  TRAINER
}

enum Gender {
  MALE
  FEMALE
  OTHER
}

enum ActivityLevel {
  SEDENTARY
  LIGHT
  MODERATE
  VERY_ACTIVE
}

enum FitnessExperience {
  BEGINNER
  INTERMEDIATE
  ADVANCED
}

enum NotificationCategory {
  ALL
  WORKOUT
  NUTRITION
  SHOP
  SYSTEM
}

enum AvatarCategory {
  TOPS
  BOTTOMS
  SHOES
  ACCESSORIES
}

enum OrderStatus {
  PENDING
  PROCESSING
  SHIPPED
  DELIVERED
  CANCELLED
}

model User {
  id                String            @id @default(uuid())
  name              String
  email             String            @unique
  passwordHash      String
  phone             String?
  avatarUrl         String?
  role              Role              @default(USER)
  isMember          Boolean           @default(false)
  isPlusMember      Boolean           @default(false)
  activePlan        String?
  gender            Gender            @default(MALE)
  age               Int               @default(24)
  heightCm          Int               @default(175)
  weightKg          Float             @default(65.0)
  activityLevel     ActivityLevel     @default(MODERATE)
  fitnessExperience FitnessExperience @default(BEGINNER)
  goal              String            @default("Build a Healthier You")
  goalSubtitle      String            @default("Stay consistent and keep going!")
  goalProgress      Float             @default(0.70)
  targetDaysPerWeek Int               @default(4)
  dailyCaloriesGoal Int               @default(2100)
  targetWeightKg    Float             @default(70.0)
  waterTargetLiters Float             @default(3.0)
  dietType          String            @default("High Protein")
  mealsPerDay       Int               @default(4)
  allergies         String[]          @default([])
  workoutType       String            @default("Strength & Hypertrophy")
  workoutDuration   Int               @default(45)
  restTimeSeconds   Int               @default(60)
  equipment         String            @default("Full Gym")
  notificationsOn   Boolean           @default(true)
  marketingUpdates  Boolean           @default(false)
  units             String            @default("Metric (kg, cm)")
  language          String            @default("English")
  appearance        String            @default("System")

  // Gamification & Avatar stats
  level             Int               @default(4)
  xp                Int               @default(320)
  maxXp             Int               @default(500)
  streakDays        Int               @default(18)
  workoutsCount     Int               @default(42)
  activeDays        Int               @default(56)

  // Relations
  refreshTokens     RefreshToken[]
  avatarConfig      AvatarConfig?
  workoutSessions   WorkoutSession[]
  foodLogs          LoggedFoodItem[]
  dailyActivities   ActivityItem[]
  cartItems         CartItem[]
  orders            Order[]
  notifications     Notification[]
  userAchievements  UserAchievement[]

  createdAt         DateTime          @default(now())
  updatedAt         DateTime          @updatedAt
}

model RefreshToken {
  id        String   @id @default(uuid())
  token     String   @unique
  userId    String
  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  revoked   Boolean  @default(false)
  expiresAt DateTime
  createdAt DateTime @default(now())
}

model AvatarConfig {
  id                   String   @id @default(uuid())
  userId               String   @unique
  user                 User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  gender               String   @default("Male")
  stageId              String   @default("start")
  equippedTopId        String?
  equippedBottomId     String?
  equippedShoesId      String?
  equippedAccessoryIds String[] @default([])
  updatedAt            DateTime @updatedAt
}

model TransformationStage {
  id                 String   @id // 'start', '1m', '2m', '3m'
  title              String
  shortLabel         String
  thumbnailPath      String
  baseModelImagePath String
  stageIndex         Int
  subtitle           String
  level              Int
  xp                 Int
  maxXp              Int
  streakDays         Int
  workouts           Int
  activeDays         Int
}

model AvatarItem {
  id                  String         @id
  name                String
  category            AvatarCategory
  imagePath           String
  layerPath           String?
  glbPath             String?
  isLocked            Boolean        @default(false)
  genderCompatibility String         @default("Both") // 'Male', 'Female', 'Both'
}

model Workout {
  id                 String           @id
  title              String
  category           String           // Strength, Cardio, HIIT, Yoga, Abs & Core, Full Body, Flexibility, Sports
  description        String
  about              String           @db.Text
  imagePath          String
  durationMinutes    Int
  calories           Int
  difficulty         String           // Beginner, Intermediate, Advanced, All Levels
  targetMuscles      String
  targetMusclesImage String
  exercises          WorkoutExercise[]
  sessions           WorkoutSession[]
  createdAt          DateTime         @default(now())
}

model Exercise {
  id              Int               @id @default(autoincrement())
  name            String
  setsReps        String
  sets            Int               @default(3)
  reps            Int               @default(15)
  durationSeconds Int               @default(30)
  restSeconds     Int               @default(30)
  targetAreas     String
  thumbnailPath   String
  heroImagePath   String?
  animationPath   String?
  videoPath       String?
  diagramPath     String?
  instructions    String[]          @default([])
  workouts        WorkoutExercise[]
}

model WorkoutExercise {
  workoutId  String
  exerciseId Int
  order      Int      @default(0)
  workout    Workout  @relation(fields: [workoutId], references: [id], onDelete: Cascade)
  exercise   Exercise @relation(fields: [exerciseId], references: [id], onDelete: Cascade)

  @@id([workoutId, exerciseId])
}

model WorkoutSession {
  id              String   @id @default(uuid())
  userId          String
  workoutId       String?
  workoutTitle    String
  caloriesBurned  Int
  durationSeconds Int
  completedAt     DateTime @default(now())
  user            User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  workout         Workout? @relation(fields: [workoutId], references: [id], onDelete: SetNull)
}

model Meal {
  id             String           @id
  title          String
  category       String           // Breakfast, Lunch, Dinner, Snacks
  description    String           @db.Text
  calories       Int
  carbs          Int
  protein        Int
  fats           Int
  imagePath      String
  tags           String[]         @default([])
  ingredients    Json             // Array of { name, amount, calories, imagePath }
  nutritionFacts Json             // Map of key-value nutritional details
  createdAt      DateTime         @default(now())
}

model LoggedFoodItem {
  id        String   @id @default(uuid())
  userId    String
  name      String
  calories  Int
  protein   Int
  carbs     Int
  fats      Int
  time      String   // e.g. "9:15 AM"
  mealType  String   // Breakfast, Lunch, Dinner, Snacks
  date      DateTime @default(now())
  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)
}

model ActivityItem {
  id        String   @id @default(uuid())
  userId    String
  date      DateTime @default(now())
  time      String
  title     String
  subtitle  String
  valueText String
  type      String   // workout, meal, water, walking
  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)
}

model DailySummary {
  id                String   @id @default(uuid())
  userId            String
  date              DateTime // Start of day date
  steps             Int      @default(0)
  targetSteps       Int      @default(10000)
  caloriesBurned    Int      @default(0)
  targetCalories    Int      @default(500)
  activeMinutes     Int      @default(0)
  targetActiveMinutes Int    @default(60)
  waterIntakeMl     Int      @default(0)
  targetWaterMl     Int      @default(3000)
  distanceKm        Float    @default(0.0)
  floorsClimbed     Int      @default(0)
  avgHeartRate      Int      @default(72)

  @@unique([userId, date])
}

model Product {
  id             String      @id
  title          String
  subtitle       String
  category       String      // Supplements, Healthy Food, Snacks, Fitness Gear, Accessories, Offers
  rating         Float       @default(4.8)
  reviewsCount   Int         @default(0)
  price          Float
  originalPrice  Float?
  imagePath      String
  isBestseller   Boolean     @default(false)
  flavorOptions  String[]    @default([])
  sizeOptions    String[]    @default([])
  galleryImages  String[]    @default([])
  nutritionFacts Json?
  benefits       String[]    @default([])
  cartItems      CartItem[]
  orderItems     OrderItem[]
  createdAt      DateTime    @default(now())
}

model CartItem {
  id        String   @id @default(uuid())
  userId    String
  productId String
  flavor    String   @default("Standard")
  size      String   @default("Standard")
  quantity  Int      @default(1)
  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  product   Product  @relation(fields: [productId], references: [id], onDelete: Cascade)

  @@unique([userId, productId, flavor, size])
}

model Order {
  id              String      @id @default(uuid())
  orderNumber     String      @unique // e.g., "FT-987654"
  userId          String
  subtotal        Float
  discount        Float       @default(0)
  deliveryFee     Float       @default(0)
  grandTotal      Float
  promoCode       String?
  status          OrderStatus @default(PROCESSING)
  shippingAddress Json?
  paymentStatus   String      @default("PAID")
  createdAt       DateTime    @default(now())
  user            User        @relation(fields: [userId], references: [id], onDelete: Cascade)
  items           OrderItem[]
}

model OrderItem {
  id        String  @id @default(uuid())
  orderId   String
  productId String
  title     String
  price     Float
  flavor    String
  size      String
  quantity  Int
  imagePath String
  order     Order   @relation(fields: [orderId], references: [id], onDelete: Cascade)
  product   Product @relation(fields: [productId], references: [id], onDelete: Restrict)
}

model Notification {
  id        String               @id @default(uuid())
  userId    String
  title     String
  message   String
  timeAgo   String?
  section   String               @default("Today") // Today, Yesterday, Earlier
  category  NotificationCategory @default(ALL)
  isRead    Boolean              @default(false)
  route     String?
  arguments Json?
  createdAt DateTime             @default(now())
  user      User                 @relation(fields: [userId], references: [id], onDelete: Cascade)
}

model Achievement {
  id            String            @id
  title         String
  subtitle      String
  description   String
  iconName      String
  iconColorHex  String
  bgColorHex    String
  totalRequired Int               @default(1)
  users         UserAchievement[]
}

model UserAchievement {
  userId          String
  achievementId   String
  isUnlocked      Boolean     @default(false)
  unlockedDate    DateTime?
  currentProgress Int         @default(0)
  user            User        @relation(fields: [userId], references: [id], onDelete: Cascade)
  achievement     Achievement @relation(fields: [achievementId], references: [id], onDelete: Cascade)

  @@id([userId, achievementId])
}

model SubscriptionPlan {
  id            String   @id
  title         String
  duration      String
  price         String
  originalPrice String?
  billingPeriod String
  badge         String?
  isPopular     Boolean  @default(false)
  features      String[] @default([])
}
```

---

## 3. COMPLETE REST API ENDPOINTS SPECIFICATION

Prefix all routes with `/api/v1`. Return clean JSON responses with standard payload shape:
```json
{
  "success": true,
  "data": { ... },
  "message": "Operation successful"
}
```
Error format:
```json
{
  "success": false,
  "error": "Error message description",
  "details": []
}
```

### A. Authentication & Onboarding (`/api/v1/auth`)
1. `POST /api/v1/auth/register` — Register new user (firstName, lastName, email, password, phone, gender, age, heightCm, weightKg, activityLevel, fitnessExperience). Returns `{ token, refreshToken, user }`.
2. `POST /api/v1/auth/login` — Login with email and password. Returns `{ token, refreshToken, user }`.
3. `POST /api/v1/auth/refresh-token` — Exchange valid refresh token for a new access token.
4. `POST /api/v1/auth/social-login` — Social sign-in (Google/Apple token verification).
5. `POST /api/v1/auth/logout` — Revoke active refresh token.
6. `GET  /api/v1/auth/me` — Get authenticated user's current session and profile.

### B. User Profile & Settings (`/api/v1/users`)
1. `GET  /api/v1/users/profile` — Get full user profile, membership status, goal progress, and stats.
2. `PUT  /api/v1/users/profile` — Update personal info (name, phone, gender, age, height, weight, avatarUrl).
3. `POST /api/v1/users/profile/photo` — Upload profile photo (multipart/form-data with file field `photo`).
4. `PUT  /api/v1/users/goals` — Update fitness goals (goal title, subtitle, targetDaysPerWeek, dailyCaloriesGoal, targetWeightKg, progress).
5. `GET  /api/v1/users/settings` — Get user preferences (nutrition preferences, allergies, workout preferences, notifications, theme).
6. `PUT  /api/v1/users/settings` — Update preferences (dietType, mealsPerDay, waterTargetLiters, allergies, equipment, workoutDuration, notificationsEnabled).

### C. Home Dashboard (`/api/v1/dashboard`)
1. `GET /api/v1/dashboard` — Aggregated dashboard payload:
   - User summary (name, avatarUrl, gender)
   - Today's goal progress percentage (e.g. 0.60)
   - Steps (7532) & Target (10000)
   - Calories burned (320) & Target (500)
   - Active minutes (45) & Target (60)
   - Water intake (1800 ml) & Target (3000 ml)
   - Recommended workouts array
   - Gender Lottie animation type hint ("male", "female", "other")

### D. Workouts & Exercises (`/api/v1/workouts` & `/api/v1/exercises`)
1. `GET  /api/v1/workouts` — Query workouts with optional filters: `category` (Strength, Cardio, HIIT, Yoga, Abs & Core, Full Body), `difficulty` (Beginner, Intermediate, Advanced), `duration` (<20, 20-30, 30+), `search`.
2. `GET  /api/v1/workouts/:id` — Get single workout with full exercises list, target muscles diagram, calories, instructions.
3. `GET  /api/v1/workouts/categories` — Get list of workout categories with card metadata (colors, icons, counts).
4. `GET  /api/v1/exercises` — List all exercises with search/targetAreas filter.
5. `GET  /api/v1/exercises/:id` — Get single exercise with instructions array, animations, videos, and tips.
6. `POST /api/v1/workouts/complete` — Log completed workout session (workoutId, workoutTitle, caloriesBurned, durationSeconds). Automatically updates user XP, streak, and daily summary!

### E. Nutrition & Meal Tracking (`/api/v1/nutrition`)
1. `GET  /api/v1/nutrition/daily` — Get today's nutritional summary (calories consumed vs goal, carbs, protein, fats, water intake, breakdown for Breakfast, Lunch, Dinner, Snacks).
2. `GET  /api/v1/nutrition/meals` — Get recommended meals catalog (filter by category, e.g. Breakfast, Lunch, Dinner, Snacks).
3. `GET  /api/v1/nutrition/meals/:id` — Meal details with ingredients, step-by-step recipe, and nutrition facts map.
4. `POST /api/v1/nutrition/log-food` — Log food item (name, mealType, calories, protein, carbs, fats, time).
5. `DELETE /api/v1/nutrition/log-food/:id` — Remove logged food item.
6. `POST /api/v1/nutrition/water` — Log water intake (+250ml, +500ml, custom amount, or reset).
7. `GET  /api/v1/nutrition/barcode/:code` — Look up packaged nutrition by barcode (returns brand, serving, macros, calories).

### F. Activity & Daily History (`/api/v1/activity`)
1. `GET /api/v1/activity/today` — Today's chronological activity timeline (workouts, meals, hydration, walks with timestamps).
2. `GET /api/v1/activity/history` — Expandable day-by-day activity history (grouped by date with daily totals for calories, active time, steps, water, and activity list).
3. `POST /api/v1/activity/log` — Record a custom activity item (time, title, subtitle, valueText, type).

### G. Progress & Analytics (`/api/v1/progress`)
1. `GET /api/v1/progress?timeframe=week` — Analytics based on timeframe (`today`, `week`, `month`, `year`):
   - Overview metrics (steps target vs actual, calories, active time, workout sessions)
   - Workouts tab data (sessions done, consistency %, total minutes, calories burned)
   - Nutrition tab data (average calories, macros distribution protein/carbs/fat, water intake)
   - Activity rings (Move ring fraction, Exercise ring fraction, Stand ring fraction, distance in km, average heart rate)
   - Daily steps chart points for graph visualization (Mon-Sun)

### H. 3D Avatar & Fitto Locker (`/api/v1/avatar`)
1. `GET /api/v1/avatar/config` — Get user's avatar configuration (gender, stageId, equippedTopId, equippedBottomId, equippedShoesId, equippedAccessoryIds, baseModelImage, 3D glb URL).
2. `PUT /api/v1/avatar/config` — Save avatar configuration (stageId, equipped items).
3. `GET /api/v1/avatar/stages` — Get all transformation stages ('start', '1m', '2m', '3m') with stats (level, XP, maxXp, streak, workouts count).
4. `GET /api/v1/avatar/locker?category=all` — Get avatar clothing items (tops, bottoms, shoes, accessories) with equipped status, unlock conditions, and gender compatibility.
5. `POST /api/v1/avatar/equip` — Equip or unequip an avatar item.

### I. Shop, Cart & Orders (`/api/v1/shop` & `/api/v1/orders`)
1. `GET  /api/v1/shop/banners` — Get promotional banners with categories.
2. `GET  /api/v1/shop/products` — Filter products by category (Supplements, Healthy Food, Snacks, Fitness Gear, Accessories, Offers), bestsellers, search.
3. `GET  /api/v1/shop/products/:id` — Product details, gallery images, flavor/size options, nutrition facts, benefits.
4. `GET  /api/v1/cart` — Get authenticated user's cart, items count, subtotal, delivery fee, and grand total.
5. `POST /api/v1/cart` — Add item to cart (productId, flavor, size, quantity).
6. `PUT  /api/v1/cart/:id` — Update quantity (increment/decrement).
7. `DELETE /api/v1/cart/:id` — Remove item from cart.
8. `POST /api/v1/cart/apply-promo` — Apply discount promo code (e.g. `FITTO20` for ₹200 off, `FITTO30` for ₹300 off). Returns validated discount and revised total.
9. `POST /api/v1/orders/checkout` — Create order from current cart, generate order ID (`#FT-XXXXXX`), clear cart, return invoice.
10. `GET /api/v1/orders` — List user's past orders with order status and items.

### J. Gamification, Badges & Subscriptions (`/api/v1/gamification` & `/api/v1/subscriptions`)
1. `GET  /api/v1/gamification/achievements` — List user achievements and badges (e.g., Early Bird, Consistency Master, Century Club, Heavy Lifter, Hydration Hero) with unlocked status, progress, and unlockedDate.
2. `GET  /api/v1/subscriptions/plans` — List available subscription tiers (Monthly, Quarterly, Annual, Plus).
3. `POST /api/v1/subscriptions/upgrade` — Upgrade user membership tier.
4. `GET  /api/v1/subscriptions/current` — View active plan details and renewal date.

### K. Notifications (`/api/v1/notifications`)
1. `GET  /api/v1/notifications?category=all` — List notifications filtered by category (all, workout, nutrition, shop, system), grouped by section (Today, Yesterday, Earlier).
2. `GET  /api/v1/notifications/unread-count` — Count unread notifications.
3. `PATCH /api/v1/notifications/:id/read` — Mark single notification as read.
4. `POST /api/v1/notifications/mark-all-read` — Mark all notifications as read.
5. `DELETE /api/v1/notifications/:id` — Delete notification.

---

## 4. SEED DATA GENERATOR (`prisma/seed.ts`)
Create a comprehensive seed script that populates realistic data matching the Fitto Flutter application:
- Demo User: `bhagwatilal.joshi@gmail.com` / Password: `Password123!`
- 8 Core Workouts (Strength, Cardio, HIIT, Yoga, Abs, Full Body, Mobility, Sports)
- 15+ Exercises with full sets, reps, duration, and instructions
- 6+ Meals (Grilled Chicken Bowl, Salmon Quinoa, Oatmeal Delight, Greek Salad, Protein Pancakes, etc.)
- 10+ Shop Products (Fitto Gold Standard 100% Whey, Fitto Micronized Creatine, Neoprene Knee Sleeves, Fitto High-Protein Snack Bars, Pro Lifting Straps, Fitto Duffel Bag)
- 4 Transformation Stages (Start, 1 Month, 2 Months, 3 Months)
- Avatar Locker Items (Performance Tee, Tech Fleece Hoodie, Training Joggers, Fitto Runner Shoes, Lifting Gloves, Smart Band)
- 7 Recent Notifications
- 6 Gamification Achievements / Badges

---

## 5. HOSTINGER DEPLOYMENT CONFIGURATION FILES

Provide the exact configuration files to host this on Hostinger (VPS or Node.js Cloud App):

### `ecosystem.config.js` (For PM2 on Hostinger VPS):
```javascript
module.exports = {
  apps: [
    {
      name: 'fitto-api',
      script: 'dist/server.js',
      instances: 'max',
      exec_mode: 'cluster',
      autorestart: true,
      watch: false,
      max_memory_restart: '1G',
      env: {
        NODE_ENV: 'production',
        PORT: 4000
      }
    }
  ]
};
```

### `Dockerfile`:
```dockerfile
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
COPY prisma ./prisma/
RUN npm ci
COPY . .
RUN npm run build
RUN npx prisma generate

FROM node:20-alpine AS runner
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/node_modules/.prisma ./node_modules/.prisma

EXPOSE 4000
CMD ["sh", "-c", "npx prisma migrate deploy && node dist/server.js"]
```

### `nginx.conf` (Hostinger VPS Reverse Proxy with SSL):
```nginx
server {
    server_name api.yourdomain.com;

    location / {
        proxy_pass http://localhost:4000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    client_max_body_size 20M;
}
```

### `HOSTINGER_DEPLOYMENT_GUIDE.md`:
Include step-by-step instructions:
1. Setting up Node.js on Hostinger VPS or hPanel Node.js Application Manager.
2. Creating PostgreSQL or MySQL database on Hostinger and setting `DATABASE_URL`.
3. Running `npm run build` and `npx prisma migrate deploy`.
4. Running `npx prisma db seed` to insert initial fitness and shop data.
5. Managing uptime with PM2 (`pm2 start ecosystem.config.js`).
6. Setting up free SSL with Certbot Let's Encrypt.
7. Testing the live API with `https://api.yourdomain.com/api/v1/dashboard` and `https://api.yourdomain.com/api-docs`.

---

Please generate the entire code structure with all files, controllers, routes, Prisma schema, seed scripts, validation schemas, and deployment instructions now!
```
