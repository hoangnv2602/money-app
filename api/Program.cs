using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using Microsoft.AspNetCore.Authorization;
using System.Text;
using Api.Src.EntityFrameworkCore;
using Api.Src.EntityFrameworkCore.Repositories;
using Api.Src.Domain.Interfaces.Repositories;
using Api.Src.Application.Auth.Services;
using Api.Src.Application.Permission.Services;
using Api.Src.Application.Role.Services;
using Api.Src.Application.Admin.Services;
using Api.Src.Application.Category.Services;
using Api.Src.Application.Customer.Services;
using Api.Src.Application.Budget.Services;
using Api.Src.Application.BudgetTemplate.Services;
using Api.Src.Application.Book.Services;
using Api.Src.Application.BookTransaction.Services;
using Api.Src.Application.Subscription.Services;
using Api.Src.Application.Notification.Services;
using Api.Src.Infrastructure.Services;
using Api.Src.Infrastructure.Data;
using Api.Src.Infrastructure.Auth;

var builder = WebApplication.CreateBuilder(args);

// Add services
builder.Services.AddControllers(options =>
{
    // Add authorization filter for permission-based access
    options.Filters.Add<PermissionAuthorizationFilter>();
});

// Configure CORS
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowFrontend", policy =>
    {
        policy.WithOrigins(
            "http://localhost:3000",
            "http://localhost:3001",
            "http://127.0.0.1:3000",
            "http://127.0.0.1:3001"
        )
        .AllowAnyMethod()
        .AllowAnyHeader()
        .AllowCredentials();
    });
});
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddOpenApi();

// Add DbContext with PostgreSQL
builder.Services.AddDbContext<AppDbContext>(options =>
{
    var connectionString = builder.Configuration.GetConnectionString("DefaultConnection")
        ?? "Host=localhost;Database=supperapp;Username=postgres;Password=postgres";
    options.UseNpgsql(connectionString);
    options.UseLazyLoadingProxies(false);
});

// Configure JWT Authentication
var jwtSecret = builder.Configuration["Jwt:Secret"] ?? "SupperAppSecretKey123456789012345678901234567890";
var jwtIssuer = builder.Configuration["Jwt:Issuer"] ?? "SupperApp";
var jwtAudience = builder.Configuration["Jwt:Audience"] ?? "SupperApp";

var jwtSettings = new JwtSettings
{
    Secret = jwtSecret,
    Issuer = jwtIssuer,
    Audience = jwtAudience,
    AccessTokenExpirationMinutes = 15,
    RefreshTokenExpirationDays = 7
};

builder.Services.AddSingleton(jwtSettings);

builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuerSigningKey = true,
        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSecret)),
        ValidateIssuer = true,
        ValidIssuer = jwtIssuer,
        ValidateAudience = true,
        ValidAudience = jwtAudience,
        ValidateLifetime = true,
        ClockSkew = TimeSpan.Zero
    };
});

// Configure Authorization with Permission Handler
builder.Services.AddAuthorization(options =>
{
    options.AddPolicy(AuthorizationPolicies.AdminOnly, policy =>
        policy.RequireAuthenticatedUser());
        
    options.AddPolicy(AuthorizationPolicies.UsersView, policy =>
        policy.Requirements.Add(new PermissionRequirement(AuthorizationPolicies.UsersView)));
        
    options.AddPolicy(AuthorizationPolicies.UsersCreate, policy =>
        policy.Requirements.Add(new PermissionRequirement(AuthorizationPolicies.UsersCreate)));
        
    options.AddPolicy(AuthorizationPolicies.UsersEdit, policy =>
        policy.Requirements.Add(new PermissionRequirement(AuthorizationPolicies.UsersEdit)));
        
    options.AddPolicy(AuthorizationPolicies.UsersDelete, policy =>
        policy.Requirements.Add(new PermissionRequirement(AuthorizationPolicies.UsersDelete)));
});

builder.Services.AddSingleton<IAuthorizationHandler, PermissionHandler>();

// Register Repositories
builder.Services.AddScoped<IAdminRepository, AdminRepository>();
builder.Services.AddScoped<IRefreshTokenRepository, RefreshTokenRepository>();
builder.Services.AddScoped<IPermissionRepository, PermissionRepository>();
builder.Services.AddScoped<IRoleRepository, RoleRepository>();
builder.Services.AddScoped<ICategoryGroupRepository, CategoryGroupRepository>();
builder.Services.AddScoped<ICategoryRepository, CategoryRepository>();
builder.Services.AddScoped<ICustomerRepository, CustomerRepository>();
builder.Services.AddScoped<IBudgetRepository, BudgetRepository>();
builder.Services.AddScoped<IBudgetTemplateRepository, BudgetTemplateRepository>();
builder.Services.AddScoped<IBookRepository, BookRepository>();
builder.Services.AddScoped<IBookTransactionRepository, BookTransactionRepository>();
builder.Services.AddScoped<ISubscriptionRepository, SubscriptionRepository>();

// Device Tokens
builder.Services.AddScoped<IDeviceTokenRepository, DeviceTokenRepository>();

// Register Services
builder.Services.AddScoped<JwtService>();
builder.Services.AddScoped<IPasswordHasher, PasswordHasher>();
builder.Services.AddScoped<IEmailService, EmailService>();
builder.Services.AddScoped<IAuthService, AuthService>();
builder.Services.AddScoped<ICustomerAuthService, CustomerAuthService>();
builder.Services.AddScoped<IPermissionService, PermissionService>();
builder.Services.AddScoped<IRoleService, RoleService>();
builder.Services.AddScoped<IAdminService, AdminService>();
builder.Services.AddScoped<ICategoryService, CategoryService>();
builder.Services.AddScoped<ICustomerService, CustomerService>();
builder.Services.AddScoped<IBudgetService, BudgetService>();
builder.Services.AddScoped<IBudgetTemplateService, BudgetTemplateService>();
builder.Services.AddScoped<IBookService, BookService>();
builder.Services.AddScoped<IBookTransactionService, BookTransactionService>();
builder.Services.AddScoped<ISubscriptionService, SubscriptionService>();

// Notification Service
builder.Services.AddScoped<INotificationService, NotificationService>();

// AppSettings
builder.Services.AddScoped(sp => new AppSettings 
{ 
    ClientUrl = builder.Configuration["App:ClientUrl"] ?? "http://localhost:3000" 
});

// EmailSettings
builder.Services.AddScoped(sp => new EmailSettings
{
    Enabled = builder.Configuration.GetValue<bool>("Email:Enabled", false),
    SmtpHost = builder.Configuration["Email:SmtpHost"] ?? "",
    SmtpPort = builder.Configuration.GetValue<int>("Email:SmtpPort", 587),
    Username = builder.Configuration["Email:Username"] ?? "",
    Password = builder.Configuration["Email:Password"] ?? "",
    UseSsl = builder.Configuration.GetValue<bool>("Email:UseSsl", true),
    FromEmail = builder.Configuration["Email:FromEmail"] ?? "",
    FromName = builder.Configuration["Email:FromName"] ?? "App"
});

// Configure JSON serialization
builder.Services.ConfigureHttpJsonOptions(options =>
{
    options.SerializerOptions.PropertyNamingPolicy = System.Text.Json.JsonNamingPolicy.CamelCase;
});

var app = builder.Build();

// Auto-migrate database and seed data on startup
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    db.Database.EnsureCreated();
    await SeedHelper.SeedAsync(db);
}

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseHttpsRedirection();
app.UseCors("AllowFrontend");
app.UseRouting();

// Authentication & Authorization
app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

app.Run();