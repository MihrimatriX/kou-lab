# Pokemon Kart Oyunu

Konsol tabanlı Pokemon temalı kart oyunu (Java). Maven ile derlenir.

## Gereksinimler

- JDK 11+
- Apache Maven 3.6+

## Derleme ve çalıştırma

```bash
cd Pokemon-Kart-Oyunu
mvn -q compile exec:java
```

Ana sınıf: `Main` (`src/main/java/Main.java`).

## Yapı

- `Pokemonlar/` — Pokemon sınıfları
- `Oyuncular/` — İnsan ve bilgisayar oyuncuları
- `Masa.java` — Oyun masası mantığı
