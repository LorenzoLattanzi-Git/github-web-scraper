library(httr)
library(rvest)
library(stringr)
library(sys)

# Function to construct the dynamic URL based on user input
construct_url <- function(query) {
  base_url <- "https://github.com/search?q="
  query <- URLencode(str_replace_all(query, "\\s+", "+"), reserved = TRUE)
  dynamic_url <- paste0(base_url, query, "&type=repositories")
  return(dynamic_url)
}

# Function to send GET request with retry logic
get_with_retry <- function(url, max_retries = 3) {
  retries <- 0
  while (retries < max_retries) {
    response <- GET(url)
    if (status_code(response) == 200) {
      return(response)
    } else {
      retries <- retries + 1
      cat("Retry", retries, "- Status code:", status_code(response), "\n")
      Sys.sleep(2^retries)  # Exponential backoff
    }
  }
  stop("Failed to retrieve data after maximum retries.")
}

# Function to scrape information from the dynamic URL
scrape_dynamic_url <- function(url) {
  response <- get_with_retry(url)
  
  # Check if the response status code is 200 (OK)
  if (status_code(response) == 200) {
    # Extract and parse HTML content
    html_content <- read_html(response)
    
    # Extract author names
    author_search_names <- html_content %>%
      html_elements(xpath="/html/body/div[1]/div[4]/main/react-app/div/div/div[1]/div/div/div[2]/div[2]/div/div[1]/div[4]/div/div/div/div/div/h3/div/div[2]") %>%
      html_text()
    
    # Extract repository names
    repositories_search_name <- html_content %>%
      html_elements(xpath="/html/body/div[1]/div[4]/main/react-app/div/div/div[1]/div/div/div[2]/div[2]/div/div[1]/div[4]/div/div/div/div/div/h3/div/div[2]") %>%
      html_text()
    
    # Extract repository names
    num_star_search <- html_content %>%
      html_elements(xpath="/html/body/div[1]/div[4]/main/react-app/div/div/div[1]/div/div/div[2]/div[2]/div/div[1]/div[4]/div/div/div/div/div/ul/li[2]/a/span") %>%
      html_text()
    
    
    #print(author_names)
    #print(repositories_name)
    
    if (length(author_search_names) > 0 && length(repositories_search_name) > 0 && length(num_star_search) > 0) {
      # Clean author names
      author_search_names <- gsub("\\s*\\n\\s*|#", "", tolower(author_search_names))
      # Add an empty string as the first element in the vector
      author_search_names <- c("", author_search_names)
      
      # Remove string after '/'
      author_search_names <- sub("/.*", "", author_search_names)
      
      # Clean repository names
      repositories_search_name <- gsub("\\s*\\n\\s*|#", "", tolower(repositories_search_name))
      # Add an empty string as the first element in the vector
      repositories_search_name <- c("", repositories_search_name)
      
      # Remove string before '/'
      repositories_search_name <- sub(".*/", "",  repositories_search_name)
      
      # Clean repository names
      num_star_search <- gsub("\\s*\\n\\s*|#", "", tolower(num_star_search))
      # Add an empty string as the first element in the vector
      num_star_search <- c("", num_star_search)
      
      #table_search_repository <- data.frame(Author_Name = author_search_names, Repositories_Name = repositories_search_name, Num_Star=num_star_search)
      
      # Create data frame
      table_search_repository <- data.frame(Author_Name = author_search_names[1:min(length(author_search_names), length(repositories_search_name), length(num_star_search))],
                                            Repositories_Name = repositories_search_name[1:min(length(author_search_names), length(repositories_search_name), length(num_star_search))],
                                            Num_Star = num_star_search[1:min(length(author_search_names), length(repositories_search_name), length(num_star_search))])
      
      
      
      return(table_search_repository)
    } else {
      print("No author names, repositories or number of star found.")
      return(NULL)
    }
  } else {
    cat("Error: Failed to retrieve data from the URL.\n")
    return(NULL)
  }
}



# Prompt user to enter search query
query <- readline(prompt = "Enter your search query: ")

# Construct dynamic URL
dynamic_url <- construct_url(query)
cat("Constructed URL:\n", dynamic_url, "\n")

# Scrape information from the dynamic URL
table_search_repository <- scrape_dynamic_url(dynamic_url)

# Print the scraped repository names
if (!is.null(table_search_repository)) {
  print("Scraped info search:")
  print(table_search_repository)
} else {
  cat("No info scraped.\n")
}




write.csv(table_search_repository, "data/github_search_output.csv")



# Read the CSV file
github_search_output <- read.csv("data/github_search_output.csv")

# View the structure of the data frame
str(github_search_output)

# View the first few rows of the data frame
head(github_search_output)

# Print the entire data frame
print(github_search_output)










