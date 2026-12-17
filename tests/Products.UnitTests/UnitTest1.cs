using Moq;
using Products.Application.Entities;
using Products.Application.Interfaces;
using Products.Application.Services;

namespace Products.UnitTests;

public class ProductServiceTests
{
    private readonly Mock<IProductRepository> _repositoryMock;
    private readonly ProductService _productService;

    public ProductServiceTests()
    {
        _repositoryMock = new Mock<IProductRepository>();

        _productService = new ProductService(
            _repositoryMock.Object);
    }
    /// <summary>
    /// Test add prodduct endpints
    /// </summary>
    [Fact]
    public async Task CreateAsync_WhenNameIsEmpty_ThrowsArgumentException()
    {
        // Arrange
        var product = new Product
        {
            Name = "",
            Price = 100,
            StockQuantity = 5
        };

        // Act & Assert
        await Assert.ThrowsAsync<ArgumentException>(
            () => _productService.CreateAsync(product));

        // Verify repository was never called
        _repositoryMock.Verify(
            repository => repository.AddAsync(
                It.IsAny<Product>()),
            Times.Never);
    }


    [Fact]
    public async Task CreateAsync_WhenProductIsValid_ReturnsCreatedProduct()
    {
        // Arrange
        var product = new Product
        {
            Name = "Keyboard",
            Description = "Mechanical keyboard",
            Price = 89.99m,
            StockQuantity = 20
        };

        _ = _repositoryMock
            .Setup(repository => repository.AddAsync(product))
            .ReturnsAsync(product);

        // Act
        var result = await _productService.CreateAsync(product);

        // Assert
        Assert.NotNull(result);
        Assert.Equal("Keyboard", result.Name);
        Assert.Equal(89.99m, result.Price);
        Assert.Equal(20, result.StockQuantity);

        _repositoryMock.Verify(
            repository => repository.AddAsync(product),
            Times.Once);
    }

    [Fact]
    public async Task CreateAsync_WhenPriceIsNegative_ThrowsArgumentException()
    {
        // Arrange
        var product = new Product
        {
            Name = "Keyboard",
            Price = -10,
            StockQuantity = 5
        };

        // Act & Assert
        await Assert.ThrowsAsync<ArgumentException>(
            () => _productService.CreateAsync(product));

        _repositoryMock.Verify(
            repository => repository.AddAsync(
                It.IsAny<Product>()),
            Times.Never);
    }


    [Fact]
    public async Task CreateAsync_WhenStockQuantityIsNegative_ThrowsArgumentException()
    {
        // Arrange
        var product = new Product
        {
            Name = "Keyboard",
            Price = 89.99m,
            StockQuantity = -5
        };

        // Act & Assert
        await Assert.ThrowsAsync<ArgumentException>(
            () => _productService.CreateAsync(product));

        _repositoryMock.Verify(
            repository => repository.AddAsync(
                It.IsAny<Product>()),
            Times.Never);
    }

    [Fact]
    public async Task GetByIdAsync_WhenProductExists_ReturnsProduct()
    {
        // Arrange
        var product = new Product
        {
            Id = 1,
            Name = "Laptop",
            Price = 1299.99m,
            StockQuantity = 10
        };

        _repositoryMock
            .Setup(repository => repository.GetByIdAsync(1))
            .ReturnsAsync(product);

        // Act
        var result = await _productService.GetByIdAsync(1);

        // Assert
        Assert.NotNull(result);
        Assert.Equal(1, result.Id);
        Assert.Equal("Laptop", result.Name);

        _repositoryMock.Verify(
            repository => repository.GetByIdAsync(1),
            Times.Once);
    }

    [Fact]
    public async Task GetByIdAsync_WhenProductDoesNotExist_ReturnsNull()
    {
        // Arrange
        _repositoryMock
            .Setup(repository => repository.GetByIdAsync(999))
            .ReturnsAsync((Product?)null);

        // Act
        var result = await _productService.GetByIdAsync(999);

        // Assert
        Assert.Null(result);

        _repositoryMock.Verify(
            repository => repository.GetByIdAsync(999),
            Times.Once);
    }


    [Fact]
    public async Task GetAllAsync_ReturnsAllProducts()
    {
        // Arrange
        var products = new List<Product>
        {
            new()
            {
                Id = 1,
                Name = "Laptop",
                Price = 1299.99m,
                StockQuantity = 10
            },
            new()
            {
                Id = 2,
                Name = "Keyboard",
                Price = 89.99m,
                StockQuantity = 20
            }
        };

        _repositoryMock
            .Setup(repository => repository.GetAllAsync())
            .ReturnsAsync(products);

        // Act
        var result = await _productService.GetAllAsync();

        // Assert
        Assert.NotNull(result);
        Assert.Equal(2, result.Count);
        Assert.Equal("Laptop", result[0].Name);
        Assert.Equal("Keyboard", result[1].Name);

        _repositoryMock.Verify(
            repository => repository.GetAllAsync(),
            Times.Once);
    }


    [Fact]
    public async Task UpdateAsync_WhenProductIsValid_CallsRepositoryUpdate()
    {
        // Arrange
        var product = new Product
        {
            Id = 1,
            Name = "Laptop",
            Description = "Updated laptop",
            Price = 1399.99m,
            StockQuantity = 15
        };

        // Act
        await _productService.UpdateAsync(product);

        // Assert
        _repositoryMock.Verify(
            repository => repository.UpdateAsync(
                It.Is<Product>(p =>
                    p.Id == 1 &&
                    p.Name == "Laptop" &&
                    p.Price == 1399.99m &&
                    p.StockQuantity == 15)),
            Times.Once);
    }

    [Fact]
    public async Task DeleteAsync_CallsRepositoryDelete()
    {
        // Arrange
        const int productId = 1;

        // Act
        await _productService.DeleteAsync(productId);

        // Assert
        _repositoryMock.Verify(
            repository => repository.DeleteAsync(productId),
            Times.Once);
    }

    [Fact]
    public async Task UpdateAsync_WhenPriceIsNegative_ThrowsArgumentException()
    {
        // Arrange
        var product = new Product
        {
            Id = 1,
            Name = "Laptop",
            Price = -100,
            StockQuantity = 10
        };

        // Act & Assert
        await Assert.ThrowsAsync<ArgumentException>(
            () => _productService.UpdateAsync(product));

        // Verify repository was never called
        _repositoryMock.Verify(
            repository => repository.UpdateAsync(
                It.IsAny<Product>()),
            Times.Never);
    }

    [Fact]
    public async Task UpdateAsync_WhenStockQuantityIsNegative_ThrowsArgumentException()
    {
        // Arrange
        var product = new Product
        {
            Id = 1,
            Name = "Laptop",
            Price = 1299.99m,
            StockQuantity = -5
        };

        // Act & Assert
        await Assert.ThrowsAsync<ArgumentException>(
            () => _productService.UpdateAsync(product));

        // Verify repository was never called
        _repositoryMock.Verify(
            repository => repository.UpdateAsync(
                It.IsAny<Product>()),
            Times.Never);
    }

    [Fact]
    public async Task GetLowStockAsync_WhenProductsHaveLowStock_ReturnsMatchingProducts()
    {
        // Arrange
        const int threshold = 5;

        var products = new List<Product>
        {
            new()
            {
                Id = 1,
                Name = "Keyboard",
                StockQuantity = 2
            },
            new()
            {
                Id = 2,
                Name = "Mouse",
                StockQuantity = 3
            }
        };

        _repositoryMock
            .Setup(repository => repository.GetLowStockAsync(threshold))
            .ReturnsAsync(products);

        // Act
        var result = await _productService.GetLowStockAsync(threshold);

        // Assert
        Assert.Equal(2, result.Count);
        Assert.All(result, product => Assert.True(product.StockQuantity < threshold));

        _repositoryMock.Verify(
            repository => repository.GetLowStockAsync(threshold),
            Times.Once);
    }

    [Fact]
    public async Task GetLowStockAsync_WhenThresholdIsNegative_ThrowsArgumentException()
    {
        // Arrange
        const int threshold = -1;

        // Act & Assert
        await Assert.ThrowsAsync<ArgumentException>(
            () => _productService.GetLowStockAsync(threshold));

        _repositoryMock.Verify(
            repository => repository.GetLowStockAsync(It.IsAny<int>()),
            Times.Never);
    }

    [Fact]
    public async Task GetLowStockAsync_WhenNoProductsMatch_ReturnsEmptyList()
    {
        // Arrange
        const int threshold = 5;

        _repositoryMock
            .Setup(repository => repository.GetLowStockAsync(threshold))
            .ReturnsAsync(new List<Product>());

        // Act
        var result = await _productService.GetLowStockAsync(threshold);

        // Assert
        Assert.Empty(result);

        _repositoryMock.Verify(
            repository => repository.GetLowStockAsync(threshold),
            Times.Once);
    }

    [Fact]
    public async Task GetLowStockAsync_WhenThresholdIsZero_PassesZeroToRepository()
    {
        // Arrange
        const int threshold = 0;

        var products = new List<Product>();

        _repositoryMock
            .Setup(repository => repository.GetLowStockAsync(threshold))
            .ReturnsAsync(products);

        // Act
        var result = await _productService.GetLowStockAsync(threshold);

        // Assert
        Assert.Empty(result);

        _repositoryMock.Verify(
            repository => repository.GetLowStockAsync(threshold),
            Times.Once);
    }
}
