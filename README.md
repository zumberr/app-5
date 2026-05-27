
Ejecucion

 URL base con `API_URL`.

flutter pub get
flutter run --dart-define=API_URL=http://localhost:8080/api


Para  Android:

flutter run --dart-define=API_URL=http://10.0.2.2:8080/api

Usuario de prueba cargado en el script SQL: `admin` / `sa`.


cd .api-src/apiMonedas
./mvnw.cmd -pl presentacion -am spring-boot:run

correr antes la db de  `monedas` y ejecutar los
scripts de `.api-src/BD Monedas/`. La API queda en `http://localhost:8080/api`.
