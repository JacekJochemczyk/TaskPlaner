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
        if (string.IsNullOrWhiteSpace(dto.Email) || !dto.Email.Contains("@"))
        {
            return BadRequest("Podaj poprawny adres email.");
        }

        if (string.IsNullOrWhiteSpace(dto.Password) ||
            dto.Password.Length < 8 ||
            !dto.Password.Any(char.IsUpper) ||
            !dto.Password.Any(char.IsDigit) ||
            !dto.Password.Any(ch => !char.IsLetterOrDigit(ch)))
        {
            return BadRequest("Hasło musi mieć minimum 8 znaków, jedną wielką literę, jedną cyfrę i jeden znak specjalny.");
        }

        var userExists = _context.Users.Any(u => u.Email == dto.Email);

        if (userExists)
        {
            return BadRequest("Konto o takim adresie email już istnieje.");
        }

        var user = new User
        {
            Email = dto.Email,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.Password)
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

        if (!BCrypt.Net.BCrypt.Verify(dto.Password, user.PasswordHash))
        {
            return Unauthorized("Nieprawidłowy email lub hasło.");
        }

        return Ok(new
        {
            id = user.Id,
            email = user.Email
        });
    }
}