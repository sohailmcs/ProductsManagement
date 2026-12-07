
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Products.Infrastructure.Persistence;

namespace Products.IntegrationTests.Infrastructure;

public class ProductsApiFactory : WebApplicationFactory<Program>
{
    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.ConfigureServices(services =>
        {
            services.RemoveAll<DbContextOptions<ProductsDbContext>>();
            services.RemoveAll<ProductsDbContext>();

            services.AddDbContext<ProductsDbContext>(options =>
            {
                options.UseInMemoryDatabase("ProductsIntegrationTests");
            });
        });
    }
}
