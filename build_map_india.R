# Generate India Air Pollution Rank Map using generalized function
source("plot_gbd_rank_map.R")
library(sf)
library(dplyr)

# Download and extract shapefile if it doesn't exist
shapefile_dir <- "assets/india_states"
shapefile_path <- file.path(shapefile_dir, "Admin2.shp")

if (!file.exists(shapefile_path)) {
  cat("Shapefile not found. Downloading and extracting...\n")
  
  # Create assets directory
  dir.create("assets", showWarnings = FALSE, recursive = TRUE)
  
  # Download URL
  download_url <- "https://zenodo.org/records/11332107/files/india_gis_states28+8_2023.rar?download=1"
  rar_file <- "assets/india_gis_states28+8_2023.rar"
  
  # Download the RAR file
  cat("Downloading shapefile from Zenodo...\n")
  download.file(download_url, rar_file, mode = "wb")
  
  # Extract RAR file (requires unar command line tool)
  cat("Extracting RAR file...\n")
  if (system("which unar", ignore.stdout = TRUE) == 0) {
    # Extract to assets directory
    system(paste("unar", rar_file, "-o", "assets/"))
    
    # Find the extracted shapefile directory and move contents to india_states
    extracted_dirs <- list.dirs("assets", recursive = FALSE)
    shapefile_dirs <- extracted_dirs[grepl("india|states|admin", extracted_dirs, ignore.case = TRUE)]
    
    if (length(shapefile_dirs) > 0) {
      # Move contents to india_states directory
      dir.create(shapefile_dir, showWarnings = FALSE, recursive = TRUE)
      system(paste("cp", file.path(shapefile_dirs[1], "*"), shapefile_dir))
      system(paste("rm -rf", shapefile_dirs[1]))
    }
    
    # Clean up RAR file
    file.remove(rar_file)
    
    cat("Shapefile downloaded and extracted successfully!\n")
  } else {
    stop("unar command not found. Please install unar or extract the RAR file manually.")
  }
}

# India specific split operations
india_splits <- list(
  list(
    original_name = "Jammu & Kashmir and Ladakh",
    split_names = c("Jammu & Kashmir", "Ladakh")
  ),
  list(
    original_name = "Other Union Territories",
    split_names = c("Puducherry", "Lakshadweep", "Andaman & Nicobar",
                   "Chandigarh", "Dadra and Nagar Haveli and Daman and Diu")
  )
)

# Load India map from shapefile
india_map <- st_read("assets/india_states/Admin2.shp")

# Rename the column to match what the plotting function expects
india_map <- india_map %>%
  rename(name = ST_NM)


plot_gbd_rank_map(
  data_file = "data/india.csv",
  country_name = "India",
  gbd_location_name = "India",
  geounit_name = "India",
  country_map_sf = india_map,
  title_text = "**Air pollution is the #1 health risk in {states_rank_1} Indian states**",
  subtitle_text = "Rank of air pollution among {n_risk_factors} GBD Level 2 risk factors by state. Health impacts are measured as DALY rate per 100,000 people.",
  rei_name = "Air pollution",
  split_operations = india_splits,
  add_label = FALSE,
  scale = 1,
  width = 11,
  height = 12,
  legend_position = "right",
  legend_direction = "vertical"
)
