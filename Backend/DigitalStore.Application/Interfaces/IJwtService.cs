
using System.Collections.Generic;
using DigitalStore.Domain.Entities;

namespace DigitalStore.Application.Interfaces
{
    public interface IJwtService
    {
        string GenerateAccessToken(User user, IEnumerable<string> roles);
        string GenerateRefreshToken();
        // ClaimsPrincipal GetPrincipalFromExpiredToken(string token);
    }
}
