
using Products.Application.Entities;
using Products.Application.Interfaces;

namespace Products.Application.Services;

public class ProductService : IProductService
{
    private readonly IProductRepository _repository;

    public ProductService(IProductRepository repository)
    {
        _repository = repository;
    }

    public async Task<Product?> GetByIdAsync(int id)
    {
        return await _repository.GetByIdAsync(id);
    }

    public async Task<IReadOnlyList<Product>> GetAllAsync()
    {
        return await _repository.GetAllAsync();
    }

    public async Task<Product> CreateAsync(Product product)
    {
        if (string.IsNullOrWhiteSpace(product.Name))
        {
            throw new ArgumentException("Product name is required.");
        }

        if (product.Price < 0)
        {
            throw new ArgumentException("Product price cannot be negative.");
        }

        if (product.StockQuantity < 0)
        {
            throw new ArgumentException("Stock quantity cannot be negative.");
        }

        return await _repository.AddAsync(product);
    }

    public async Task UpdateAsync(Product product)
    {
        if (string.IsNullOrWhiteSpace(product.Name))
        {
            throw new ArgumentException("Product name is required.");
        }

        if (product.Price < 0)
        {
            throw new ArgumentException("Product price cannot be negative.");
        }

        if (product.StockQuantity < 0)
        {
            throw new ArgumentException("Stock quantity cannot be negative.");
        }

        await _repository.UpdateAsync(product);
    }

    public async Task DeleteAsync(int id)
    {
        await _repository.DeleteAsync(id);
    }

    public async Task<IReadOnlyList<Product>> GetLowStockAsync(int threshold)
    {
        if (threshold < 0)
        {
            throw new ArgumentException("Stock threshold cannot be negative.");
        }

        return await _repository.GetLowStockAsync(threshold);
    }
}
