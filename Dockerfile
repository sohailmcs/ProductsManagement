# Stage 1: Build
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build

WORKDIR /src

# Copy solution and project files
COPY ProductsManagement.slnx ./

COPY src/Products.API/Products.API.csproj src/Products.API/
COPY src/Products.Application/Products.Application.csproj src/Products.Application/
COPY src/Products.Infrastructure/Products.Infrastructure.csproj src/Products.Infrastructure/

# Restore dependencies
RUN dotnet restore src/Products.API/Products.API.csproj

# Copy remaining source code
COPY . .

# Publish API
WORKDIR /src/src/Products.API
RUN dotnet publish Products.API.csproj -c Release -o /app/publish --no-restore

# Stage 2: Runtime
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final

WORKDIR /app

COPY --from=build /app/publish .

# ASP.NET Core listens on port 8080
ENV ASPNETCORE_HTTP_PORTS=8080

EXPOSE 8080

ENTRYPOINT ["dotnet", "Products.API.dll"]
