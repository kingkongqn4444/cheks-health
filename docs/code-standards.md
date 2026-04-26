# Cheks Health Ecosystem - Code Standards & Guidelines

**Version:** v0.1.0
**Last Updated:** 2026-04-26
**Applies to:** NestJS Backend, Flutter Frontend, Admin Dashboard (Next.js)

---

## General Principles

- **YAGNI (You Aren't Gonna Need It):** Don't add features/complexity until required
- **KISS (Keep It Simple, Stupid):** Prefer simplicity; avoid over-engineering
- **DRY (Don't Repeat Yourself):** Extract common patterns into reusable modules/functions
- **Readability > Cleverness:** Code is read 10x more than written
- **Security First:** Validate input, escape output, use HTTPS/TLS, manage secrets safely

---

## File Naming & Organization

### NestJS Backend

#### File Naming Convention
```
kebab-case.ts for all files

Examples:
- src/modules/auth/auth.module.ts
- src/modules/auth/auth.controller.ts
- src/modules/auth/auth.service.ts
- src/modules/auth/firebase-auth.guard.ts
- src/modules/auth/dto/register.dto.ts
- src/common/decorators/current-user.decorator.ts
- src/common/filters/exception.filter.ts
```

#### Directory Structure
```
backend/
├── src/
│   ├── main.ts                           # Entry point
│   ├── app.module.ts                     # Root module
│   ├── modules/                          # Feature modules
│   │   ├── {feature}/
│   │   │   ├── {feature}.module.ts       # Module definition
│   │   │   ├── {feature}.controller.ts   # HTTP endpoints
│   │   │   ├── {feature}.service.ts      # Business logic
│   │   │   ├── dto/                      # Data transfer objects
│   │   │   │   ├── create-{entity}.dto.ts
│   │   │   │   └── update-{entity}.dto.ts
│   │   │   ├── entities/                 # Database entities (if using TypeORM)
│   │   │   └── interfaces/               # TypeScript interfaces
│   │   └── {feature}/
│   ├── common/                           # Shared code
│   │   ├── decorators/
│   │   ├── guards/                       # Auth, roles, etc.
│   │   ├── interceptors/                 # Response transform, logging
│   │   ├── pipes/                        # Input validation
│   │   ├── filters/                      # Exception handling
│   │   └── constants.ts
│   └── config/                           # Configuration
│       ├── database.config.ts
│       ├── redis.config.ts
│       ├── firebase.config.ts
│       └── jwt.config.ts
├── prisma/
│   ├── schema.prisma
│   ├── seed.ts
│   └── migrations/
├── test/
├── .env.example
└── package.json
```

### Flutter Frontend

#### File Naming Convention
```
snake_case.dart for all files

Examples:
- lib/main.dart
- lib/features/auth/screens/login_screen.dart
- lib/features/auth/controllers/auth_controller.dart
- lib/features/auth/models/user_model.dart
- lib/core/theme/app_theme.dart
```

#### Directory Structure (Per Feature)
```
lib/
├── main.dart
├── core/
│   ├── di/                              # Dependency injection setup
│   ├── routing/                         # Navigation/routing
│   ├── theme/
│   │   └── app_theme.dart
│   ├── utils/
│   │   ├── validators.dart
│   │   ├── app_constants.dart
│   │   └── logger.dart
│   └── extensions/                      # Dart extensions
├── features/
│   └── {feature}/
│       ├── screens/                     # Full pages
│       │   └── {feature}_screen.dart
│       ├── controllers/                 # State & logic (Riverpod)
│       │   └── {feature}_controller.dart
│       ├── models/                      # Local DTOs
│       │   └── {entity}_model.dart
│       ├── widgets/                     # Reusable components
│       │   ├── {widget_name}_widget.dart
│       │   └── ...
│       └── repositories/                # Data access (if needed)
└── pubspec.yaml
```

#### Shared Packages
```
packages/
├── cheks_core/
│   ├── lib/
│   │   ├── models/                      # Shared models
│   │   ├── enums/                       # Shared enums
│   │   ├── constants/                   # Constants
│   │   └── utils/                       # Utility functions
│   └── pubspec.yaml
├── cheks_api/
│   ├── lib/
│   │   ├── client/
│   │   │   └── dio_client.dart
│   │   ├── models/                      # API request/response DTOs
│   │   ├── interceptors/
│   │   └── exceptions/
│   └── pubspec.yaml
├── cheks_auth/
│   ├── lib/
│   │   ├── firebase_auth_service.dart
│   │   ├── providers/
│   │   └── models/
│   └── pubspec.yaml
├── cheks_ui/
│   ├── lib/
│   │   ├── theme/
│   │   ├── widgets/                     # Design system components
│   │   └── constants/
│   └── pubspec.yaml
└── cheks_health_charts/
    ├── lib/
    │   ├── widgets/                     # Chart components
    │   └── models/
    └── pubspec.yaml
```

### Next.js Admin Dashboard (Phase 4)

#### File Naming Convention
```
PascalCase for components, kebab-case for utilities/pages

Examples:
- components/UserManagement.tsx
- pages/dashboard.tsx
- utils/api-client.ts
- hooks/useAuth.ts
```

---

## Language-Specific Standards

### TypeScript (NestJS + Next.js)

#### Naming Conventions
```typescript
// Classes: PascalCase
class UserService {}
class FirebaseAuthGuard {}

// Interfaces: PascalCase with I prefix (optional, trending away)
interface IUser {}
interface User {}  // Preferred

// Types: PascalCase
type UserRole = 'patient' | 'technician' | 'admin';

// Functions & methods: camelCase
function getUserProfile() {}
async registerUser(phone: string) {}

// Constants: UPPER_SNAKE_CASE
const API_BASE_URL = 'https://api.example.com';
const MAX_RETRIES = 3;

// Variables: camelCase
let isLoading = false;
const userData: IUser = {};
```

#### Code Style
```typescript
// Imports: Organized by source (absolute → relative)
import { Module } from '@nestjs/common';
import { PrismaService } from './prisma.service';

// Use async/await, not .then()
async function fetchUser(id: string) {
  return await userService.findById(id);
}

// Avoid any, use explicit types
function processMetric(metric: HealthMetric): string {
  return metric.evaluation;
}

// Use const by default, let when needed, never var
const immutableValue = 42;
let counter = 0;

// Arrow functions for callbacks, regular for exports
const users = data.map((item) => item.name);
export function createUser(dto: CreateUserDto) {}

// One class/interface per file (unless very small)
// Maximum file size: 200 lines

// Explicit error handling
try {
  await database.query();
} catch (error) {
  logger.error('Query failed', error);
  throw new InternalServerErrorException('Database error');
}
```

#### NestJS Specific
```typescript
// Decorator order (top to bottom): Route → Method → Guards
@Controller('users')
export class UsersController {
  @Get('me')
  @UseGuards(FirebaseAuthGuard)
  @HttpCode(200)
  async getCurrentUser(@CurrentUser() user: User) {
    return user;
  }
}

// Service dependency injection
@Injectable()
export class UsersService {
  constructor(private prisma: PrismaService) {}
}

// DTO validation with class-validator
import { IsNotEmpty, IsEmail, MinLength } from 'class-validator';

export class CreateUserDto {
  @IsNotEmpty()
  @IsEmail()
  email: string;

  @MinLength(8)
  password: string;
}

// Exception handling
import { BadRequestException, NotFoundException } from '@nestjs/common';

throw new NotFoundException('User not found');
throw new BadRequestException('Invalid input');

// Module organization
@Module({
  imports: [PrismaModule, ConfigModule],
  controllers: [UsersController],
  providers: [UsersService],
  exports: [UsersService],  // If used by other modules
})
export class UsersModule {}
```

---

### Dart (Flutter)

#### Naming Conventions
```dart
// Classes: PascalCase
class UserModel {}
class AuthController {}

// Methods & functions: camelCase
void initializeApp() {}
Future<User> fetchUser(String id) async {}

// Constants: lowerCamelCase or ALL_CAPS
const maxRetries = 3;
const MAX_RETRIES = 3;

// Variables: camelCase
String userName = '';
bool isLoading = false;

// Private: _leadingUnderscore
class _PrivateWidget extends StatelessWidget {}
String _apiKey = '';

// Enums: camelCase with PascalCase values
enum MetricType { bloodPressure, heartRate, bmi }

// Type parameters: PascalCase (T, S, Item)
class Cache<T> {}
```

#### Code Style
```dart
// Formatting: Use `dart format` (automatic)
// Linting: Follow `analysis_options.yaml`

// Use `const` for compile-time constants
const String appName = 'Cheks';

// Prefer `final` over `var` for readability
final user = User.fromJson(data);  // var is fine here
final List<String> names = [];      // Type explicit for clarity

// Null safety: Use ! sparingly, prefer ?? and ?.
String? lastName;
String fullName = firstName + (lastName ?? '');

// Use spread operators
final items = [...baseItems, ...moreItems];

// Async/await, not `.then()`
final data = await fetchData();

// String interpolation
print('User: $userName, ID: ${user.id}');

// Single responsibility
class UserRepository {
  Future<User> getUser(String id) async => ...
}

class UserViewModel extends ChangeNotifier {
  // Use this, not direct repo calls
  final _repo = UserRepository();
}
```

#### Widget Structure
```dart
// Stateless for simple UI
class MetricCard extends StatelessWidget {
  final HealthMetric metric;

  const MetricCard({required this.metric});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Text(metric.type),
          _buildValue(),
        ],
      ),
    );
  }

  Widget _buildValue() => Text(metric.value.toString());
}

// Stateful with logic
class AuthScreen extends StatefulWidget {
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading ? _buildLoading() : _buildForm(),
    );
  }

  Widget _buildLoading() => Center(child: CircularProgressIndicator());

  Widget _buildForm() => Form(
    child: Column(children: [...]),
  );
}

// Riverpod for state management
final userProvider = FutureProvider<User>((ref) async {
  return await userService.getCurrentUser();
});

class Dashboard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    return user.when(
      data: (u) => Text(u.name),
      loading: () => CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
    );
  }
}
```

---

## API & Database Standards

### RESTful API Conventions

```
GET    /users/me                    # Fetch current user
GET    /users/{id}                  # Fetch user by ID
POST   /users                       # Create user
PATCH  /users/{id}                  # Partial update
DELETE /users/{id}                  # Delete user

GET    /health-metrics              # List (with filters)
GET    /health-metrics/latest       # Special endpoint
POST   /health-metrics              # Create metric
GET    /health-metrics/{id}         # Get specific metric
```

#### Response Format
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "name": "John Doe",
    "createdAt": "2026-04-26T10:00:00Z"
  },
  "error": null,
  "meta": {
    "timestamp": "2026-04-26T10:00:00Z"
  }
}
```

#### Error Response Format
```json
{
  "success": false,
  "data": null,
  "error": {
    "code": "INVALID_INPUT",
    "message": "Validation failed",
    "details": [
      {
        "field": "email",
        "message": "Invalid email format"
      }
    ]
  }
}
```

### Database Standards

#### Column Naming
```sql
-- snake_case for all column names
id, user_id, firebase_uid, created_at, updated_at

-- Foreign key: {table_singular}_id
user_id, booking_id, metric_id

-- Boolean columns: is_{adjective}
is_active, is_verified, is_deleted

-- Timestamp columns: {action}_at
created_at, updated_at, deleted_at, verified_at
```

#### Table Naming
```sql
-- plural, snake_case
users, bookings, health_metrics, metric_evaluations

-- Junction tables: {table1}_{table2}
user_roles, booking_services
```

#### Constraints
```sql
-- Primary key
id UUID PRIMARY KEY DEFAULT gen_random_uuid()

-- Foreign keys with cascade
user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE

-- Unique constraints
UNIQUE (email), UNIQUE (phone)

-- Indexes for frequent queries
CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_health_metrics_user_type_date ON health_metrics(user_id, metric_type, measured_at DESC);

-- Check constraints for enums
CONSTRAINT check_role CHECK (role IN ('patient', 'technician', 'admin'))
```

---

## Testing Standards

### NestJS Backend Testing

```typescript
// Unit test structure
describe('UserService', () => {
  let service: UserService;
  let prisma: PrismaService;

  beforeEach(async () => {
    const module = await Test.createTestingModule({
      providers: [UserService, PrismaService],
    }).compile();

    service = module.get(UserService);
    prisma = module.get(PrismaService);
  });

  it('should create a user', async () => {
    const dto = { email: 'test@example.com', password: 'pass123' };
    const result = await service.create(dto);
    expect(result).toBeDefined();
  });

  it('should throw error on duplicate email', async () => {
    // ... setup
    await expect(service.create(dto)).rejects.toThrow(ConflictException);
  });
});
```

### Flutter Widget Testing

```dart
void main() {
  group('LoginScreen', () {
    testWidgets('should display login form', (tester) async {
      await tester.pumpWidget(const LoginScreen());
      expect(find.byType(TextField), findsWidgets);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('should show error on invalid input', (tester) async {
      await tester.pumpWidget(const LoginScreen());
      await tester.enterText(find.byType(TextField), 'invalid');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });
}
```

---

## Git & Commit Standards

### Commit Message Format (Conventional Commits)

```
<type>(<scope>): <subject>

<body>

<footer>
```

#### Types
- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation
- `style:` Formatting (no logic change)
- `refactor:` Code restructuring (no behavior change)
- `test:` Tests only
- `chore:` Dependencies, build config, etc.

#### Examples
```
feat(auth): add phone OTP verification
fix(health-metrics): correct evaluation thresholds
docs: update system architecture
refactor(users): extract profile validation logic
test(auth): add login test cases
chore(deps): upgrade NestJS to 10.0
```

### Branch Naming
```
feature/{feature-name}
fix/{bug-description}
refactor/{component-name}
docs/{topic}

Examples:
- feature/family-profiles
- fix/metric-evaluation-bug
- refactor/auth-module
```

---

## Security Standards

### Authentication
- [ ] Always verify Firebase tokens server-side
- [ ] Use JWT with short expiry (15 min access, 7 day refresh)
- [ ] Implement token refresh rotation
- [ ] Store secrets in AWS Secrets Manager, not .env

### Input Validation
- [ ] Validate all DTOs with class-validator
- [ ] Sanitize string inputs (trim, lowercase where applicable)
- [ ] Reject oversized payloads (limit 10MB)
- [ ] Validate file uploads (type, size)

### Database Security
- [ ] Use parameterized queries (Prisma handles this)
- [ ] Hash passwords with bcrypt (min 10 rounds)
- [ ] Encrypt PII at application level
- [ ] Implement row-level security for multi-tenant data

### API Security
- [ ] HTTPS/TLS 1.3 only
- [ ] CORS: Whitelist specific origins
- [ ] Rate limiting: 100 req/min per IP
- [ ] CSRF: Use SameSite cookies

### Secrets Management
- [ ] Never commit `.env` files
- [ ] Use `.env.example` for required keys
- [ ] Rotate secrets every 90 days
- [ ] Use AWS Secrets Manager in production

---

## Documentation Standards

### Code Comments
```typescript
// Use for WHY, not WHAT
// Good: Token expires in 15 min to balance security and UX
const TOKEN_EXPIRY = 15 * 60 * 1000;

// Bad: Decrement counter
counter--;

// Use JSDoc for public functions
/**
 * Evaluates a health metric against configured thresholds.
 * @param metric - The metric to evaluate
 * @returns 'good' | 'warning' | 'danger'
 */
function evaluateMetric(metric: HealthMetric): string {}
```

### README Files
- Project purpose and tech stack
- Setup instructions
- Running tests
- Contributing guidelines
- License

### API Documentation
- OpenAPI/Swagger for backend APIs
- Request/response examples
- Error codes and meanings
- Authentication requirements

---

## Performance Standards

### Backend
- [ ] API p95 response time < 200ms
- [ ] Database queries < 100ms
- [ ] Cache hit ratio > 70%
- [ ] Error rate < 1%

### Frontend
- [ ] App startup time < 3s
- [ ] Screen transition < 500ms
- [ ] List scroll 60 FPS
- [ ] Binary size < 100MB

### Database
- [ ] Indexes on all WHERE, JOIN, ORDER BY columns
- [ ] Monthly partitioning for large tables
- [ ] Queries monitored, slow query log enabled
- [ ] Connection pool: 10-20 connections

---

## Code Review Checklist

- [ ] Code compiles without errors
- [ ] Follows naming and style conventions
- [ ] Tests pass (unit + integration)
- [ ] Error handling is comprehensive
- [ ] Security best practices applied
- [ ] No console.log or debug code left
- [ ] Comments explain WHY, not WHAT
- [ ] Performance acceptable (no obvious bottlenecks)
- [ ] Database changes backward-compatible
- [ ] Documentation updated

---

## Tools & Linting

### NestJS Backend
- **Linter:** ESLint
- **Formatter:** Prettier
- **Config:** `.eslintrc.js`, `.prettierrc`

### Flutter Frontend
- **Linter:** dart analyze
- **Formatter:** dart format
- **Config:** `analysis_options.yaml`

### Enforce Standards
```bash
# Backend: Lint before commit
npm run lint
npm run format:fix

# Frontend: Lint before commit
dart analyze
dart format -w .
```

---

## Versioning

- **Semantic Versioning:** MAJOR.MINOR.PATCH
- **Phase 1:** v0.1.0 (beta)
- **Phase 2+:** v0.2.0, v1.0.0 (GA)
- **Tag releases:** `git tag v0.1.0`

---

## When in Doubt

1. **Read existing code** — Follow established patterns
2. **Simplify** — Less code, fewer dependencies
3. **Test** — Write tests for critical logic
4. **Document** — Explain non-obvious decisions
5. **Review** — Get peer feedback before merging
