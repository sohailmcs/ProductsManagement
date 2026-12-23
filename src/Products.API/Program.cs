using Products.Application.Interfaces;
using Products.Infrastructure.Repositories;
using Products.Application.Services;
using Microsoft.EntityFrameworkCore;
using Products.Infrastructure.Persistence;


var builder = WebApplication.CreateBuilder(args);

// Add services to the container.

builder.Services.AddControllers();
// Learn more about configuring OpenAPI at https://aka.ms/aspnet/openapi
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.Services.AddDbContext<ProductsDbContext>(options =>
    options.UseSqlServer(
        builder.Configuration.GetConnectionString("DefaultConnection")));

builder.Services.AddScoped<IProductRepository, ProductRepository>();



builder.Services.AddScoped<IProductService, ProductService>();
var app = builder.Build();

var applyMigrationsOnStartup =
    app.Configuration.GetValue<bool?>(
        "Database:ApplyMigrationsOnStartup") ?? true;

if (applyMigrationsOnStartup)
{
    using var scope = app.Services.CreateScope();

    var dbContext = scope.ServiceProvider
        .GetRequiredService<ProductsDbContext>();

    if (dbContext.Database.IsRelational() && builder.Configuration.GetValue<bool>("Database:ApplyMigrationsOnStartup", true))
    {
        dbContext.Database.Migrate();
    }
}

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}
app.UseHttpsRedirection();

app.UseAuthorization();

app.MapControllers();

app.Run();
public partial class Program { }