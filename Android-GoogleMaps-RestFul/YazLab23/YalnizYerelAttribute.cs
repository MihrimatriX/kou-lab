using System;
using System.Net;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace YazLab23
{
    /// <summary>
    /// Yönetim işlemlerinde oturum yoktur; bu yüzden yalnızca sunucunun çalıştığı bilgisayardan
    /// (localhost) kullanılabilir. API telefona açıldığında ağdakiler kayıtları değiştiremez.
    /// </summary>
    [AttributeUsage(AttributeTargets.Class | AttributeTargets.Method)]
    public sealed class YalnizYerelAttribute : Attribute, IAuthorizationFilter
    {
        public void OnAuthorization(AuthorizationFilterContext context)
        {
            IPAddress ip = context.HttpContext.Connection.RemoteIpAddress;
            string host = context.HttpContext.Request.Host.Host;
            bool yerel = ip != null && IPAddress.IsLoopback(ip) &&
                (host.Equals("localhost", StringComparison.OrdinalIgnoreCase) || host == "127.0.0.1" || host == "[::1]");
            if (!yerel)
            {
                context.Result = new ContentResult
                {
                    StatusCode = StatusCodes.Status403Forbidden,
                    ContentType = "text/plain; charset=utf-8",
                    Content = "Bu işlem yalnızca sunucunun çalıştığı bilgisayardan (localhost) yapılabilir."
                };
            }
        }
    }
}
