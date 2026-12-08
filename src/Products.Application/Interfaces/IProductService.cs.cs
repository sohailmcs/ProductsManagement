
using Products.Application.Entities;

namespace Products.Application.Interfaces;

public interface IProductService
{
    Task<Product?> GetByIdAsync(int id);

    Task<IReadOnlyList<Product>> GetAllAsync();

    Task<Product> CreateAsync(Product product);

    Task UpdateAsync(Product product);

    Task DeleteAsync(int id);
    Task<IReadOnlyList<Product>> GetLowStockAsync(int threshold);
}
