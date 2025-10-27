# Example: Generate Pakistan Air Pollution Rank Map using generalized function

source("plot_gbd_rank_map.R")

# India specific split operations
pakistan_splits <- list(
  list(original_name = "Islamabad Capital Territory", split_names = c("F.C.T.")),
  list(original_name = "Azad Jammu & Kashmir", split_names = c("Azad Kashmir")),
  list(original_name = "Khyber Pakhtunkhwa", split_names = c("K.P.")),
  list(original_name = "Gilgit-Baltistan", split_names = c("Northern Areas")),
  list(original_name = "Balochistan", split_names = c("Baluchistan")),
  list(original_name = "Sindh", split_names = c("Sind"))
)

plot_gbd_rank_map(
  data_file = "data/pakistan.csv",
  country_name = "Pakistan",
  gbd_location_name = "Pakistan",
  geounit_name = "Pakistan",
  title_text = "**Air pollution is the #2 health risk in Pakistan states**",
  subtitle_text = "Rank of air pollution among {n_risk_factors} GBD Level 2 risk factors by province. Health impacts are measured as DALY rate per 100,000 people.",
  rei_name = "Air pollution",
  split_operations = pakistan_splits,
  add_label = FALSE,
  scale = 1,
  width = 11,
  height = 12,
  legend_position = "right",
  legend_direction = "vertical"
)

