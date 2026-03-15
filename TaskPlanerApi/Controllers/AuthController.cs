using Microsoft.AspNetCore.Mvc;
using TaskPlanerApi.Data;
using TaskPlanerApi.DTOs;
using TaskPlanerApi.Models;

namespace TaskPlanerApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly AppDbContext _context;

    public AuthController(AppDbContext context)
    {
        _context = context;
    }

    [HttpPost("register")]
    public IActionResult Register(RegisterDto dto)
    {
        var userExists = _context.Users.Any(u => u.Email == dto.Email);

        if (userExists)
        {
            return BadRequest("Użytkownik o takim emailu już istnieje.");
        }

        var user = new User
        {
            Email = dto.Email,
            PasswordHash = dto.Password
        };

        _context.Users.Add(user);
        _context.SaveChanges();

        return Ok("Rejestracja zakończona sukcesem.");
    }

    [HttpPost("login")]
    public IActionResult Login(LoginDto dto)
    {
        var user = _context.Users.FirstOrDefault(u => u.Email == dto.Email);

        if (user == null)
        {
            return Unauthorized("Nieprawidłowy email lub hasło.");
        }

        if (user.PasswordHash != dto.Password)
        {
            return Unauthorized("Nieprawidłowy email lub hasło.");
        }

        return Ok("Logowanie zakończone sukcesem.");
}
}