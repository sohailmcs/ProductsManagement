
using System.Net;
using Products.IntegrationTests.Infrastructure;

namespace Products.IntegrationTests;

public class ProductsApiTests
{
    [Fact]
    public async Task GetAll_WhenNoProductsExist_ReturnsOkAndEmptyList()
    {
        // Arrange
        await using var factory = new ProductsApiFactory();
        using var client = factory.CreateClient();

        // Act
        var response = await client.GetAsync("/api/products");


        // Assert
        var content = await response.Content.ReadAsStringAsync();

        Console.WriteLine($"HTTP Status: {response.StatusCode}");
        Console.WriteLine($"Response Body: {content}");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("[]", content);
    }
}
