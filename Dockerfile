# Byg applikationen med .NET SDK
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Gendan NuGet-pakker i et separat lag, som Docker kan genbruge
COPY src/Lommeregner/Lommeregner.csproj src/Lommeregner/
RUN dotnet restore src/Lommeregner/Lommeregner.csproj

# Kopier kildekoden og publicer applikationen
COPY src/ src/
RUN dotnet publish src/Lommeregner/Lommeregner.csproj \
    --configuration Release \
    --no-restore \
    --output /app

# Det endelige image indeholder kun runtime og det publicerede program
FROM mcr.microsoft.com/dotnet/runtime:10.0 AS final
WORKDIR /app
COPY --from=build /app .

# Kor som almindelig bruger
USER $APP_UID
ENTRYPOINT ["dotnet", "Lommeregner.dll"]
