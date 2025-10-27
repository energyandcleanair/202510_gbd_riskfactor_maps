# Example: Generate Pakistan Air Pollution Rank Map using generalized function

source("plot_gbd_rank_map.R")

# Philippines province mappings (excluding NCR which is handled via combine_operations)
philippines_splits <- list(
  list(original_name = "Occidental Mindoro", split_names = c("Mindoro Occidental")),
  list(original_name = "Oriental Mindoro", split_names = c("Mindoro Oriental")),
  list(original_name = "Samar (Western Samar)", split_names = c("Samar")),
  list(original_name = "Zamboanga Del Norte", split_names = c("Zamboanga del Norte")),
  list(original_name = "Zamboanga Del Sur", split_names = c("Zamboanga del Sur")),
  list(original_name = "Lanao Del Norte", split_names = c("Lanao del Norte")),
  list(original_name = "Lanao Del Sur", split_names = c("Lanao del Sur")),
  list(original_name = "Davao Del Sur", split_names = c("Davao del Sur")),
  list(original_name = "Davao Del Norte", split_names = c("Davao del Norte")),
  list(original_name = "Davao Occidental", split_names = c("Davao")),
  list(original_name = "Cotabato (North Cotabato)", split_names = c("Cotabato")),
  list(original_name = "Agusan Del Norte", split_names = c("Agusan del Norte")),
  list(original_name = "Agusan Del Sur", split_names = c("Agusan del Sur")),
  list(original_name = "Surigao Del Sur", split_names = c("Surigao del Sur")),
  list(original_name = "Surigao Del Norte", split_names = c("Surigao del Norte")),
  list(original_name = "Dinagat Islands", split_names = c("Surigao del Norte")),
  # Keep NCR as one region for GBD data
  list(original_name = "National Capital Region", split_names = c("National Capital Region"))
)

# Combine NCR subdivisions into one region
philippines_combines <- list(
  list(
    original_name = "National Capital Region",
    combine_names = c("Manila", "Quezon City", "Caloocan", "Las Pinas", "Makati", "Malabon",
                     "Mandaluyong City", "Marikina", "Muntinlupa", "Navotas", "Olongapo",
                     "Paranaque", "Pasay", "Pasig", "Pateros", "San Juan", "Taguig", "Valenzuela")
  )
)

plot_gbd_rank_map(
  data_file = "data/philippines.csv",
  country_name = "Philippines",
  gbd_location_name = "Philippines",
  geounit_name = "Philippines",
  title_text = "**Air pollution is the #1 health risk in {states_rank_1} Philippines regions**",
  subtitle_text = "Rank of air pollution among {n_risk_factors} GBD Level 2 risk factors by region. Health impacts are measured as DALY rate per 100,000 people.",
  rei_name = "Air pollution",
  split_operations = philippines_splits,
  combine_operations = philippines_combines,
  add_label = FALSE,
  scale = 1,
  width = 14,
  height = 10,
  legend_position = "right",
  legend_direction = "vertical",
  increase_plot_margin_around_logo=T
)

