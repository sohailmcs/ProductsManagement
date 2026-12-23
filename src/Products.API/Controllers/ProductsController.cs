
using Microsoft.AspNetCore.Mvc;
using Products.Application.DTOs;
using Products.Application.Interfaces;
using Products.Application.Mappings;

namespace Products.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ProductsController : ControllerBase
{
    private readonly IProductService _productService;
    /// <summary>
    /// dependancy injection
    /// </summary>
    /// <param name="productService"></param>
    public ProductsController(IProductService productService)
    {
        _productService = productService;
    }

    /// <summary>
    /// Get all products using this
    /// </summary>
    /// <returns>All product</returns>
    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<ProductResponseDto>>> GetAll()
    {
        var products = await _productService.GetAllAsync();

        var response = products
            .Select(product => product.ToResponseDto())
            .ToList();

        return Ok(response);
    }


    [HttpGet("{id:int}")]
    public async Task<ActionResult<ProductResponseDto>> GetById(int id)
    {
        var product = await _productService.GetByIdAsync(id);

        if (product is null)
        {
            return NotFound();
        }

        return Ok(product.ToResponseDto());
    }

    [HttpPost]
    public async Task<ActionResult<ProductResponseDto>> Create(
        ProductRequestDto request)
    {
        var product = request.ToEntity();

        var createdProduct = await _productService.CreateAsync(product);

        var response = createdProduct.ToResponseDto();

        return CreatedAtAction(
            nameof(GetById),
            new { id = response.Id },
            response);
    }


    [HttpPut("{id:int}")]
    public async Task<IActionResult> Update(
        int id,
        ProductRequestDto request)
    {
        var existingProduct = await _productService.GetByIdAsync(id);
        if (existingProduct is null)
        {
            return NotFound();
        }
        existingProduct.Name = request.Name;
        existingProduct.Description = request.Description;
        existingProduct.Price = request.Price;
        existingProduct.StockQuantity = request.StockQuantity;

        await _productService.UpdateAsync(existingProduct);

        return NoContent();
    }


    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        var existingProduct = await _productService.GetByIdAsync(id);

        if (existingProduct is null)
        {
            return NotFound();
        }

        await _productService.DeleteAsync(id);

        return NoContent();
    }

    [HttpGet("low-stock")]
    public async Task<ActionResult<IReadOnlyList<ProductResponseDto>>> GetLowStock(
        [FromQuery] int threshold = 10)
    {
        if (threshold < 0)
        {
            return BadRequest("Threshold cannot be negative.");
        }

        var products = await _productService.GetLowStockAsync(threshold);

        var response = products
            .Select(product => product.ToResponseDto())
            .ToList();

        return Ok(response);
    }

}
