using Microsoft.AspNetCore.Mvc;
using TaskPlanerApi.Data;
using TaskPlanerApi.DTOs;
using TaskPlanerApi.Models;

namespace TaskPlanerApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class TasksController : ControllerBase
{
    private readonly AppDbContext _context;

    public TasksController(AppDbContext context)
    {
        _context = context;
    }

    [HttpPost]
    public IActionResult CreateTask(CreateTaskDto dto)
    {
        var userExists = _context.Users.Any(u => u.Id == dto.UserId);

        if (!userExists)
        {
            return BadRequest("Użytkownik nie istnieje.");
        }

        var task = new TaskItem
        {
            Title = dto.Title,
            Description = dto.Description,
            TaskDate = dto.TaskDate,
            IsDone = false,
            UserId = dto.UserId
        };

        _context.Tasks.Add(task);
        _context.SaveChanges();

        return Ok(task);
    }

    [HttpGet("user/{userId}")]
    public IActionResult GetUserTasks(int userId)
    {
        var tasks = _context.Tasks
            .Where(t => t.UserId == userId)
            .OrderBy(t => t.TaskDate)
            .ToList();

        return Ok(tasks);
    }

    [HttpGet("by-date")]
    public IActionResult GetTasksByDate([FromQuery] int userId, [FromQuery] DateTime date)
    {
        var tasks = _context.Tasks
            .Where(t => t.UserId == userId && t.TaskDate.Date == date.Date)
            .OrderBy(t => t.TaskDate)
            .ToList();

        return Ok(tasks);
    }

    [HttpGet("ping")]
    public IActionResult Ping()
    {
        return Ok("NOWY TASKS CONTROLLER DZIALA");
    }

    [HttpPut("{id}/status")]
    public IActionResult UpdateTaskStatus(int id, UpdateTaskStatusDto dto)
    {
        var task = _context.Tasks.FirstOrDefault(t => t.Id == id);

        if (task == null)
        {
            return NotFound("Zadanie nie istnieje.");
        }

        task.IsDone = dto.IsDone;
        _context.SaveChanges();

        return Ok(task);
    }



    [HttpDelete("{id}")]
    public IActionResult DeleteTask(int id)
    {
        var task = _context.Tasks.FirstOrDefault(t => t.Id == id);

        if (task == null)
        {
            return NotFound("Zadanie nie istnieje.");
        }

        _context.Tasks.Remove(task);
        _context.SaveChanges();

        return Ok("Zadanie zostało usunięte.");
    }

    [HttpGet("upcoming/{userId}")]
    public IActionResult GetUpcomingTasks(int userId)
    {
        var today = DateTime.Today;

        var tasks = _context.Tasks
            .Where(t => t.UserId == userId && t.TaskDate.Date >= today)
            .OrderBy(t => t.TaskDate)
            .Take(5)
            .ToList();

            return Ok(tasks);
    }


}