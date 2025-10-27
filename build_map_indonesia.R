# Example: Generate Indonesia Air Pollution Rank Map

source("plot_gbd_rank_map.R")

# Define any split operations needed for Indonesia
# (adjust based on your actual data)
indonesia_splits <- list(
  list(original_name = "North Sumatra", split_names = c("Sumatera Utara")),
  list(original_name = "West Sumatra", split_names = c("Sumatera Barat")),
  list(original_name = "South Sumatra", split_names = c("Sumatera Selatan")),
  list(original_name = "Riau Islands", split_names = c("Kepulauan Riau")),
  list(original_name = "West Java", split_names = c("Jawa Barat")),
  list(original_name = "Jakarta", split_names = c("Jakarta Raya")),
  list(original_name = "Bangka-Belitung Islands", split_names = c("Bangka-Belitung")),
  list(original_name = "Central Java", split_names = c("Jawa Tengah")),
  list(original_name = "East Java", split_names = c("Jawa Timur")),
  list(original_name = "West Nusa Tenggara", split_names = c("Nusa Tenggara Barat")),
  list(original_name = "East Nusa Tenggara", split_names = c("Nusa Tenggara Timur")),
  list(original_name = "West Kalimantan", split_names = c("Kalimantan Barat")),
  list(original_name = "South Kalimantan", split_names = c("Kalimantan Selatan")),
  list(original_name = "Central Kalimantan", split_names = c("Kalimantan Tengah")),
  list(original_name = "East Kalimantan", split_names = c("Kalimantan Timur")),
  list(original_name = "North Sulawesi", split_names = c("Sulawesi Utara")),
  list(original_name = "Central Sulawesi", split_names = c("Sulawesi Tengah")),
  list(original_name = "South Sulawesi", split_names = c("Sulawesi Selatan")),
  list(original_name = "Southeast Sulawesi", split_names = c("Sulawesi Tenggara")),
  list(original_name = "West Sulawesi", split_names = c("Sulawesi Barat")),
  list(original_name = "West Papua", split_names = c("Papua Barat")),
  list(original_name = "North Maluku", split_names = c("Maluku Utara"))
)

plot_gbd_rank_map(
  data_file = "data/indonesia.csv",
  country_name = "Indonesia",
  gbd_location_name = "Indonesia",
  geounit_name = "Indonesia",
  title_text = "**Ranking of air pollution risk factor in Indonesia provinces**",
  subtitle_text = "Rank of air pollution among {n_risk_factors} GBD Level 2 risk factors by province. Health impacts are measured as DALY rate per 100,000 people.",
  rei_name = "Air pollution",
  split_operations = indonesia_splits,
  scale = 1,
  width = 11,
  height = 6,
  legend_position = "right",
  legend_direction = "vertical"
)

