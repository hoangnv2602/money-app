FROM mcr.microsoft.com/dotnet/sdk:11.0 AS build
WORKDIR /src
COPY . .
RUN dotnet publish src/DDD.HttpApi.Host -c Release -o /out/api \
 && dotnet publish src/DDD.DbMigrator -c Release -o /out/migrator

FROM mcr.microsoft.com/dotnet/aspnet:11.0
WORKDIR /app
COPY --from=build /out/api .
COPY --from=build /out/migrator /migrator
# Ảnh đính kèm nằm ở ổ gắn ngoài; tạo sẵn thư mục để ổ mới nhận đúng chủ, app không chạy bằng root.
RUN mkdir /photos && chown $APP_UID /photos
USER $APP_UID
ENV ASPNETCORE_ENVIRONMENT=Production Storage__PhotoPath=/photos
ENTRYPOINT ["dotnet", "DDD.HttpApi.Host.dll", "--urls", "http://0.0.0.0:8080"]
