
using Products.Application.DTOs;
using Products.Application.Entities;
using Products.Application.Mappings;

namespace Products.UnitTests.Mappings;

public class ProductMappingTests
{
    [Fact]
    public void ToEntity_WhenRequestDtoIsValid_ReturnsMappedProduct()
    {
        // Arrange
        var dto = new ProductRequestDto
        {
            Name = "Laptop",
            Description = "Business laptop",
            Price = 1500m,
            StockQuantity = 10
        };

        // Act
        var result = dto.ToEntity();

        // Assert
        Assert.Equal(dto.Name, result.Name);
        Assert.Equal(dto.Description, result.Description);
        Assert.Equal(dto.Price, result.Price);
        Assert.Equal(dto.StockQuantity, result.StockQuantity);
    }

    [Fact]
    public void ToResponseDto_WhenProductIsValid_ReturnsMappedDto()
    {
        // Arrange
        var createdAt = new DateTime(2026, 12, 7, 10, 0, 0, DateTimeKind.Utc);

        var product = new Product
        {
            Id = 1,
            Name = "Laptop",
            Description = "Business laptop",
            Price = 1500m,
            StockQuantity = 10,
            CreatedAtUtc = createdAt
        };

        // Act
        var result = product.ToResponseDto();

        // Assert
        Assert.Equal(product.Id, result.Id);
        Assert.Equal(product.Name, result.Name);
        Assert.Equal(product.Description, result.Description);
        Assert.Equal(product.Price, result.Price);
        Assert.Equal(product.StockQuantity, result.StockQuantity);
        Assert.Equal(product.CreatedAtUtc, result.CreatedAtUtc);
    }
}
