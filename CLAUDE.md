# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**TaskFlow** is a Rails 8 task management application with team collaboration features. It implements a multi-tenant architecture where users belong to teams, teams own projects, and projects contain tasks.

## Technology Stack

- **Rails**: 8.0.3
- **Ruby**: 3.3.5
- **Database**: SQLite3 (development)
- **Frontend**: Hotwire (Turbo + Stimulus), Importmap
- **Authorization**: Pundit
- **Authentication**: Custom cookie-based sessions (see Authentication Concern)
- **Background Jobs**: Solid Queue (Rails 8 default)
- **Caching**: Solid Cache (Rails 8 default)
- **Action Cable**: Solid Cable (Rails 8 default)
- **Deployment**: Kamal

## Development Commands

### Running the Application
```bash
bin/dev                    # Start development server
rails server               # Alternative way to start server
```

### Database
```bash
rails db:create            # Create database
rails db:migrate           # Run migrations
rails db:seed              # Seed database
rails db:reset             # Drop, create, migrate, and seed
```

### Testing
```bash
rails test                 # Run all tests
rails test test/models/user_test.rb              # Run specific test file
rails test test/models/user_test.rb:10            # Run specific test line
rails test:system          # Run system tests
```

### Code Quality
```bash
rubocop                    # Run RuboCop linter
rubocop -a                 # Auto-fix RuboCop issues
brakeman                   # Security vulnerability scan
annotate                   # Add schema annotations to models
```

### Rails 8 Solid Gems Setup
```bash
rails solid_queue:install  # Install Solid Queue (background jobs)
rails solid_cache:install  # Install Solid Cache (caching)
rails solid_cable:install  # Install Solid Cable (Action Cable)
```

### Deployment
```bash
kamal init                 # Initialize Kamal deployment
kamal setup                # Setup servers
kamal deploy               # Deploy application
```

## Architecture & Data Model

### Multi-Tenant Hierarchy

```
User (email, password)
  ↓ has_many :memberships
Membership (role: admin|member)
  ↓ belongs_to :team
Team (name, slug)
  ↓ has_many :projects
Project (name, description, status, archived)
  ↓ has_many :tasks
Task (title, description, status, priority, due_date)
  ↓ has_many :comments, :task_activities
  ↓ belongs_to :assigned_to (User)
  ↓ belongs_to :created_by (User)
  ↓ has_many_attached :attachments
```

### Key Design Patterns

**1. Current Context (ActiveSupport::CurrentAttributes)**
- Located in `app/models/current.rb`
- Thread-safe storage for: `Current.session`, `Current.user`, `Current.team`
- Used throughout the application to access current request context
- Automatically cleared between requests

**2. Authorization with Pundit**
- All controllers inherit from `ApplicationController` which includes `Pundit::Authorization`
- Policy files in `app/policies/` define authorization rules
- `after_action :verify_authorized` ensures policies are checked
- `after_action :verify_policy_scoped` ensures scoping on index actions
- Skip Pundit with `skip_pundit?` method (currently checks for devise/admin controllers)

**3. Authentication Concern**
- Located in `app/controllers/concerns/authentication.rb`
- Cookie-based session management (signed, httponly, lax same-site)
- `require_authentication` before_action enforces login
- Controllers can use `allow_unauthenticated_access` to bypass
- Sessions track user_agent and ip_address

**4. Real-time Updates with Turbo**
- Projects use `broadcast_refreshes` for automatic Turbo updates
- Tasks broadcast updates to specific project channels: `"project_#{project_id}_tasks"`
- Target format: `"task_#{id}"`

**5. Activity Logging**
- Tasks automatically log changes via `after_update :log_activity`
- Creates `TaskActivity` records with `saved_changes` hash
- Uses `Current.user` to track who made changes

**6. Personal Teams**
- Users automatically get a personal team on creation (`after_create :create_personal_team`)
- Personal teams use slug format: `"#{name.parameterize}-#{SecureRandom.hex(3)}"`
- User is automatically set as admin of their personal team

### Enums

**Membership Roles**: `member`, `admin`
**Project Status**: `active`, `on_hold`, `completed`
**Task Status**: `backlog`, `todo`, `in_progress`, `review`, `done`
**Task Priority**: `low`, `medium`, `high`, `urgent`

### Background Jobs

Jobs are processed by Solid Queue (database-backed). Available jobs:
- `TaskNotificationJob` - Notify users about task changes
- `AiTaskSuggestionJob` - AI-powered task suggestions
- `FileProcessingJob` - Process file attachments
- `CommentNotification` - Notify about new comments
- `DailyDigestJob` - Send daily digest emails

### Important Scopes

**Projects**:
- `Project.not_archived` - Active projects
- `Project.archived_projects` - Archived projects

**Tasks**:
- `Task.incomplete` - Tasks not marked as done
- `Task.overdue` - Incomplete tasks past due_date

## Code Conventions

### Models
- Use Annotate gem to keep schema comments up-to-date
- Enums should use string values (Rails 8 default): `enum :status, { active: "active" }`
- Use `belongs_to :user, class_name: "User", foreign_key: "assigned_to_id"` for non-conventional associations
- Broadcast changes with Turbo for real-time updates where appropriate

### Controllers
- Include appropriate concerns (`Authentication`, `Pundit::Authorization`)
- Set `Current.team` in controllers that operate in team context (use `set_current_team`)
- Use Pundit's `authorize` and `policy_scope` methods
- Handle `Pundit::NotAuthorizedError` with redirect and flash message

### Authorization
- Policy classes follow naming convention: `<Model>Policy`
- Implement `Scope` inner class for index actions
- Default to deny-all in `ApplicationPolicy`, explicitly allow in subclasses
- Check team membership in policies: `user.member_of?(record.team)`
- Check admin status: `user.admin_of?(record.team)`

### Views
- Use Turbo Streams for dynamic updates
- Follow Hotwire conventions (minimal JavaScript)
- Stimulus controllers for interactive components

### Testing
- Use Rails 8 default testing setup (Minitest)
- System tests with Capybara + Selenium WebDriver
- Bullet gem configured to detect N+1 queries in development

## Common Gotchas

1. **Team Context**: Many operations require `Current.team` to be set. Use `set_current_team` before_action.

2. **Membership Validation**: There's a typo in `membership.rb:25` - `vaildates` should be `validates`. This may cause validation issues.

3. **Pundit Verification**: The `skip_pundit?` method checks for `devise_controller?` but this app doesn't use Devise - it uses custom authentication. This check is currently ineffective.

4. **Task Assignment**: Tasks have both `assigned_to` and `created_by` users. The `assigned_to` is optional, but `created_by` is required.

5. **Slug Generation**: Teams and potentially other models use slug-based URLs. Slugs are auto-generated with format: `"#{name.parameterize}-#{SecureRandom.hex(3)}"`

6. **Activity Logging**: Task changes are automatically logged. Be aware that updates will create `TaskActivity` records using `Current.user` - ensure it's set.

7. **Real-time Updates**: Tasks broadcast updates after save. Ensure Turbo Streams are properly configured on the frontend to receive these broadcasts.

## Development Setup Notes

- Bullet gem is configured in `config/initializers/bullet.rb` to help detect N+1 queries
- Annotate gem should be run after migrations to update model schema comments
- RuboCop uses Rails Omakase configuration
- Brakeman configured for security scanning
