# Load necessary libraries
if (!require("stringr")) {
  install.packages("stringr")
}
library(stringr)


library(tidyverse)
library(rvest)
library(httr)

# Function to execute topic file
execute_topic_file <- function() {
  source("topicquery.r", local = TRUE)
}

# Function to execute trending file
execute_trending_file <- function() {
  source("trendingquery.R", local = TRUE)
}

# Function to execute trending file
execute_search_file <- function() {
  source("searchbarquery.R", local = TRUE)
}




# Loop to run the main file repeatedly
repeat {
  # Prompt user for input
  user_input <- tolower(readline(prompt = "Enter 'topic' to explore GitHub topics or 'trending' to view trending repositories or 'search' to  search on the searchbar: "))
  
  # Execute the appropriate file based on user input
  if (str_detect(user_input, "topic")) {
    execute_topic_file()
  } else if (str_detect(user_input, "trending")) {
    execute_trending_file()
  } else if (str_detect(user_input, "search")) {
    execute_search_file()
  }
  else {
    cat("Invalid input. Please enter 'topic' or 'trending' or 'search'.\n")
    next  # Skip to the next iteration of the loop if input is invalid
  }
  
  # Prompt user to decide whether to run the main file again
  run_again <- tolower(readline(prompt = "Do you want to run the main file again? (yes/no): "))
  if (run_again != "yes" && run_again != "y") {
    break  # Exit the loop if user does not want to run the main file again
  }
}



