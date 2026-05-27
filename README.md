# app_monedas

Aplicacion Flutter para el examen de integracion con APIs. Consume la API
`apiMonedas` del repositorio `frayosorio/IUPB_PDM_APIs`.

## Endpoints usados

- `GET /api/usuarios/validar/{usuario}/{clave}`
- `GET /api/monedas/listar`
- `POST /api/monedas/listarporperiodo`

## Ejecucion

La URL base se puede configurar con `API_URL`.

```bash
flutter pub get
flutter run --dart-define=API_URL=http://localhost:8080/api
```

Para emulador Android, usa:

```bash
flutter run --dart-define=API_URL=http://10.0.2.2:8080/api
```

Usuario de prueba cargado en el script SQL: `admin` / `sa`.

## API local

El repositorio de referencia quedo clonado en `.api-src/`. Para levantar la API:

```bash
cd .api-src/apiMonedas
./mvnw.cmd -pl presentacion -am spring-boot:run
```

Antes de correrla, crea la base de datos PostgreSQL `monedas` y ejecuta los
scripts de `.api-src/BD Monedas/`. La API queda en `http://localhost:8080/api`.
