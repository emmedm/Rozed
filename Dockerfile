FROM mcr.microsoft.com/dotnet/core/sdk:3.1 AS build
WORKDIR /app

COPY . ./

# Install node for frontend
RUN curl -fsSL https://deb.nodesource.com/setup_16.x | bash -
RUN apt-get install -y nodejs

# Build frontend
WORKDIR /app/FrontEndWeb
RUN npm install
RUN npm run build

# Build backend
WORKDIR /app
RUN dotnet publish WebApp/WebApp.csproj -c Release -o out

FROM mcr.microsoft.com/dotnet/core/aspnet:3.1 AS runtime
WORKDIR /app

# Install FFmpeg for runtime
RUN apt-get update && apt-get install -y ffmpeg

COPY --from=build /app/out .
COPY --from=build /app/WebApp/wwwroot ./wwwroot
COPY --from=build /app/WebApp/categoriassettings.json ./
COPY --from=build /app/WebApp/generalsettings.json ./

EXPOSE 80

ENTRYPOINT ["dotnet", "WebApp.dll"]
