# Solución de Business Intelligence y Big Data — Droguería DITEMED

Repositorio oficial del proyecto de Inteligencia de Negocios desarrollado para **Dispositivos Technologies Médicos S.A.C. (DITEMED)**, enfocado en centralizar la gestión de inventarios, compras y ventas mediante un Data Warehouse corporativo y tableros interactivos en Power BI.

---

## Contexto y Problemática
DITEMED es una droguería peruana dedicada a la comercialización de dispositivos médico-quirúrgicos para clínicas y hospitales en Lima. El diagnóstico inicial identificó tres puntos críticos:
* **80% de operaciones manuales** en bases de datos sin normalización adecuada.
* **Desfase de 12 a 24 horas** entre el equipo de ventas y el almacén, generando ventas de productos sin stock disponible.
* **Ausencia de alertas automatizadas de caducidad**, ocasionando pérdidas económicas por vencimiento de insumos médicos.

---

## Arquitectura y Metodología
El proyecto se diseñó bajo la **Metodología de Modelado Dimensional de Ralph Kimball** y una **Arquitectura Big Data de 6 capas**:

1. **Fuentes de Datos:** Sistemas transaccionales de ventas, facturación e inventario.
2. **Ingesta e Integración (ETL):** Paquetes en **SQL Server Integration Services (SSIS)** con validaciones de integridad (`Lookup`) y carga incremental periódica cada **60 minutos**.
3. **Almacenamiento (`DITEMED_DW`):** Data Warehouse en **SQL Server** estructurado bajo un **Esquema en Estrella**:
   * **Tablas de Hechos:** `FACT_VENTAS`, `FACT_COMPRAS`
   * **Tablas de Dimensiones:** `DIM_PRODUCTO`, `DIM_ENTIDAD`, `DIM_USUARIO`, `DIM_ALMACEN`, `DIM_TIEMPO`
4. **Procesamiento Analítico:** Cubos OLAP para consultas multidimensionales de baja latencia.
5. **Explotación y Visualización:** Dashboards y reportes interactivos en **Microsoft Power BI**.
6. **Gobierno y Seguridad:** Políticas de calidad de datos, auditoría y control de accesos.

---

## Contenido del Repositorio
* `DITEMED_DW_Script.sql`: Script DDL para la creación de la base de datos `DITEMED_DW`, tablas dimensionales, tablas de hechos, llaves foráneas y consultas analíticas SQL que responden a las 4 preguntas de negocio.
* `README.md`: Documentación técnica y funcional del proyecto.

---

## Preguntas de Negocio Resueltas
1. **Ingresos por Categoría:** Identificación de *Implantes y Prótesis* como motor financiero (54.24% de los ingresos).
2. **Desempeño Comercial:** Ranking de vendedores, ticket promedio y evolución mensual de ventas.
3. **Rentabilidad (Margen Bruto):** Cálculo de margen unitario y porcentual por dispositivo y categoría médica.
4. **Evolución de Facturación y Riesgo Crediticio:** Monitoreo de ventas al contado vs. crédito (30 y 60 días) y detección de cartera vencida por institución de salud.

---

## Autor
* **Estudiante:** Galvez Colvaque, Omar Antonio
* **Curso:** Business Intelligence and Big Data (2026)
* **Institución:** Universidad César Vallejo — Escuela Profesional de Ingeniería de Sistemas
