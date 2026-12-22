# A un RUC de distancia

### La brecha de crédito entre los pequeños negocios del Perú

En el Perú, el **27,9 %** de los pequeños negocios con RUC tiene un préstamo, frente al **11,4 %** de los que no tienen RUC. Al comparar negocios similares, la diferencia baja de 16,5 a **9,4 puntos**, pero no desaparece.

![Dashboard del proyecto](imagenes/dashboard.png)

## La pregunta

¿Cuánto se asocia tener RUC con tener un préstamo, al comparar negocios similares en ventas, trabajadores, rubro, antigüedad, región, área y edad, sexo y educación del dueño?

El proyecto empezó con otra pregunta: si a los negocios nuevos les prestan menos. Los datos mostraron que la antigüedad influye poco y que la diferencia constante estaba en el RUC, así que cambié el enfoque.

## Hallazgos

- **El 85,7 % de los negocios opera sin RUC**, de unos 4,76 millones estimados.
- **La brecha aparece en todos los niveles de ventas.** En los dos quintiles más bajos hay pocos casos con RUC y la diferencia no es concluyente.
- **El tamaño explica parte de la brecha.** Los controles explican cerca del 43 %; el resto persiste.
- **La mayoría no busca crédito.** El 72 % de quienes no tienen préstamo ni tarjeta dice que no lo necesita o no le interesa.
- **La antigüedad del negocio no muestra un efecto claro** (p = 0,11).

| Modelo | Brecha (puntos) | Intervalo de 95 % |
|---|---|---|
| Sin ajustar | 16,5 | 13,6 a 19,3 |
| + ventas y trabajadores | 9,5 | 6,9 a 12,1 |
| + rubro y antigüedad | 9,7 | 6,9 a 12,5 |
| + región y área | 10,1 | 7,3 a 13,0 |
| + edad, sexo y educación del dueño | **9,4** | 6,5 a 12,3 |

La brecha también se mantiene en las [siete pruebas de robustez](resultados/gold_robustez.csv), por ejemplo solo entre quienes buscan crédito (17,9 puntos) o solo entre dueños sin trabajadores (9,2).

## Datos

**Fuente:** INEI, Encuesta Nacional de Hogares (ENAHO) 2025 anual.

| Módulo | Contenido | Filas |
|---|---|---|
| 05 | Empleo e Ingresos: préstamos, razones, datos del dueño | 84 853 personas |
| 77 | Trabajador Independiente: RUC, ventas, antigüedad, trabajadores | 18 737 negocios |

El análisis usa **14 086 negocios** principales con información completa, y el modelo 14 082. Los porcentajes están ponderados con el factor de expansión del INEI.

Los microdatos no están en este repositorio. Se descargan gratis de [Microdatos del INEI](https://proyectos.inei.gob.pe/microdatos/).

## Cómo está construido

```
CSV del INEI ──> Bronze ──────────> Silver ──────────> Gold ────────────────> Modelo y dashboard
                 datos originales   una fila por       tablas de análisis     regresión logística
                 en Delta           negocio, limpia    y quintiles de ventas  y robustez
```

- **Databricks** con tablas Delta y arquitectura medallón
- **SQL** para limpiar, unir y agregar
- **Python** (pandas, statsmodels) para la exploración y el modelo

**Método:** regresión logística ponderada, con errores estándar agrupados por conglomerado. La brecha ajustada es la diferencia promedio en la probabilidad de tener préstamo si el mismo negocio tuviera o no RUC.

## Contenido

| Ruta | Qué hay |
|---|---|
| [`notebooks/brecha_credito_mype.ipynb`](notebooks/brecha_credito_mype.ipynb) | Todo el proceso, documentado paso a paso y con sus resultados |
| [`sql/dashboard.sql`](sql/dashboard.sql) | Consultas para armar el dashboard en Databricks |
| [`resultados/`](resultados) | Tablas finales en CSV |
| [`imagenes/`](imagenes) | Dashboard y gráficos |

## Cómo reproducirlo

1. En [Microdatos del INEI](https://proyectos.inei.gob.pe/microdatos/), entra a **ENAHO Metodología Actualizada → Condiciones de Vida y Pobreza → 2025 → Anual** y descarga en CSV los módulos 05 y 77.
2. En Databricks, crea un volumen y sube los dos ZIP sin descomprimir.
3. Importa el notebook, cambia la variable `ruta` por la de tu volumen y ejecuta todo.

Las celdas SQL usan el catálogo `workspace` y el esquema `credito_mype`. Si falta `statsmodels`, instálalo con `%pip install statsmodels`.

## Límites

- **Es una asociación, no una causa.** Los datos no prueban que sacar RUC haga que te presten. También puede ocurrir que alguien saque RUC para pedir un préstamo.
- **El préstamo es del dueño**, no necesariamente del negocio.
- **No se conocen** el monto, la tasa ni el historial crediticio.
- **No aparecen los negocios que ya cerraron.**
- Los grupos con menos de 100 casos (por ejemplo, transporte o construcción con RUC) deben leerse con cautela.

## Autor

**Sebastian Cieza** · [GitHub](https://github.com/sebastiancieza27102021-dot)
