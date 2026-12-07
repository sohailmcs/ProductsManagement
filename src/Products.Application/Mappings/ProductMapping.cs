
using Products.Application.DTOs;
using Products.Application.Entities;

namespace Products.Application.Mappings;

public static class ProductMapping
{
    public static Product ToEntity(this ProductRequestDto dto)
    {
        return new Product
        {
            Name = dto.Name,
            Description = dto.Description,
            Price = dto.Price,
            StockQuantity = dto.StockQuantity
        };
    }

    public static  ProductResponseDto ToResponseDto(this Product product)
    {
        return new ProductResponseDto
        {
            Id = product.Id,
            Name = product.Name,
            Description = product.Description,
            Price = product.Price,
            StockQuantity = product.StockQuantity,
            CreatedAtUtc = product.CreatedAtUtc
        };
    }
}
