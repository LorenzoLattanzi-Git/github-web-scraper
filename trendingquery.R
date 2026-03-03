list.of.packages <- c('tidyverse', 'rvest', 'httr')
new.packages <- list.of.packages[!(list.of.packages %in% installed.packages()[,"Package"])]
if(length(new.packages)) install.packages(new.packages)

if (!require("stringr")) {
  install.packages("stringr")
}



library(tidyverse)
library(rvest)
library(httr)

# URL of the page
page_url <- "https://github.com/trending"





scrape_trending_info <- function(page_url) {
  
  page_content <- read_html(page_url)
  
  # Extract author names
  author_name <- page_content %>%
    #html_elements(xpath="/html/body/div[1]/div[4]/main/div[3]/div/div[2]/article/h2/a") %>%
    html_elements(xpath="//article//h2/a") %>%
    html_text()
  
  # Extract repository names
  repositories_name <- page_content %>%
    html_elements(xpath="/html/body/div[1]/div[4]/main/div[3]/div/div[2]/article/h2/a") %>%
    html_text()
  
  # Extract number of stars
  num_star <- page_content %>%
    #html_elements(xpath="/html/body/div[1]/div[4]/main/div[3]/div/div[2]/article/div[2]/span[3]") %>%
    html_elements(xpath="//article//span[@class='d-inline-block float-sm-right']") %>%
    html_text()
  
  # Check if all elements are non-empty
  if (length(author_name) == 0 || length(repositories_name) == 0 || length(num_star) == 0) {
    print("No elements selected with the provided XPath.")
    return(NULL)
  }
  
  # Clean and preprocess data
  author_name <- gsub("\\s*\\n\\s*|#", "", tolower(author_name))
  repositories_name <- gsub("\\s*\\n\\s*|#", "", tolower(repositories_name))
  num_star <- gsub("\\s*\\n\\s*|#", "", tolower(num_star))
  
  # Add an empty string as the first element in the vectors
  author_name <- c("", author_name)
  repositories_name <- c("", repositories_name)
  num_star <- c("", num_star)
  
  
  
  
  
  if (length(author_name) > 0) {
    # Remove '/topics/' from each URL and store the remaining part in a list
    author_name <- sub("/.*", "",  author_name)
    #print("aythor name")
    #print(author_name)
  } else {
    print("No elements selected with the provided XPath.")
    return(NULL)
  }
  
  if (length(repositories_name) > 0) {
    # Remove '/topics/' from each URL and store the remaining part in a list
    repositories_name <- sub(".*/", "", repositories_name)
    #print("repositoreis name")
    #print(repositories_name)
  } else {
    print("No elements selected with the provided XPath.")
    return(NULL)
  }
  
  
  # Create data frame
  table_trending_repository <- data.frame(Author_Name = author_name, Repositories_Title = repositories_name, Num_Star = num_star)
  
  return(table_trending_repository)
  return(author_name)
  return(list(trending_info = table_trending_repository, author_name = author_name))
}






# Call the function with table_content as input
trending_info <- scrape_trending_info(page_url)




# Check if the function returned valid output
if (!is.null(trending_info)) {
  #Print the data frame
  print(trending_info)
} else {
  print("No repository information found.")
}






# Function to get the list of author names from GitHub trending page
get_author_list <- function(page_url) {
  page_content <- read_html(page_url)
  
  # Extract author names
  author_name <- page_content %>%
    html_elements(xpath="//article//h2/a") %>%
    html_text()
  
  # Clean and preprocess author names
  author_name <- gsub("\\s*\\n\\s*|#", "", tolower(author_name))
  
  # Remove string after '/'
  author_name <- sub("/.*", "", author_name)
  
  # Remove duplicates
  author_name <- unique(author_name)
  
  return(author_name)
}



# Get the list of author names
author_list <- get_author_list(page_url)

# Function to generate a dynamic URL using author_name
generate_author_url <- function(author_name) {
  github_url <- "https://github.com/"
  author_name <- enc2native(author_name)  # Convert to native encoding
  author_url <- paste0(github_url, author_name)
  return(author_url)
}

# Get the author name from the user
author_name <- readline(prompt = "Enter the author name: ")

# Generate the dynamic URL
author_url <- generate_author_url(author_name)

# Print the generated URL
print(author_url)





post_response <- GET(
  url = author_url,
  #body = author_name,
  encode = "form",
)





print(post_response$status_code)


profile_content <- content(post_response)

scrape_profile_info <- function(profile_content) {
  
  # Extract pop repositories
  user_name <- profile_content %>%
    html_elements(xpath="  /html/body/div[1]/div[4]/main/div[2]/div/div[1]/div/div[2]/div[1]/div[2]/h1/span[1]") %>%
    html_text()
  

  
  # Extract pop repositories
  #pop_repositories <- profile_content %>%
    #html_elements(xpath="/html/body/div[1]/div[4]/main/div[2]/div/div[2]/turbo-frame/div/div[1]/div/ol/li/div/div/div/span/a/span") %>%
    #html_text()
  
  # Extract pop repositories
  pop_repositories <- profile_content %>%
    html_elements(xpath="/html/body/div[1]/div[4]/main/div[2]/div/div[2]/turbo-frame/div/div[1]/div/ol/li/div/div/div/div/span/a/span") %>%
    html_text()
  
  
  
  # Extract num followers
  followers <- profile_content %>%
    html_elements(xpath="/html/body/div[1]/div[4]/main/div[2]/div/div[1]/div/div[2]/div[2]/div[2]/div[2]/div/a[1]/span") %>%
    html_text()
  
  # Extract num following
  following <- profile_content %>%
    html_elements(xpath="/html/body/div[1]/div[4]/main/div[2]/div/div[1]/div/div[2]/div[2]/div[2]/div[2]/div/a[2]/span") %>%
    html_text()
  
  # Check if all elements are non-empty
  if (length(followers) == 0 && length(following) == 0 && length(pop_repositories) == 0) {
    print("No elements selected with the provided XPath.")
    return(NULL)
  }
  
  # Clean and preprocess data
  user_name <- gsub("\\s*\\n\\s*|#", "", tolower(user_name))
  followers <- gsub("\\s*\\n\\s*|#", "", tolower(followers))
  following <- gsub("\\s*\\n\\s*|#", "", tolower(following))
  pop_repositories <- gsub("\\s*\\n\\s*|#", "", tolower(pop_repositories))
  
  #Create data frame for profile information
  table_user <- data.frame(User_Name = user_name)
  
  # Create data frame for follow information
  table_follow <- data.frame(Followers = followers, Following = following)
  
  # Create data frame for popular repositories
  table_pop_repositories <- data.frame(Popular_Repositories = pop_repositories)
  
  
  #return(table_pop_repositories)
  
  
  # Write data frames to CSV files
  write.csv(table_user, file = "profile_information.csv", row.names = FALSE)
  write.csv(table_follow, file = "follow_information.csv", row.names = FALSE)
  write.csv(table_pop_repositories, file = "popular_repositories.csv", row.names = FALSE)
  
  # Print confirmation messages
  #cat("Profile information saved to 'profile_information.csv'\n")
  #cat("Profile information saved to 'follow_information.csv'\n")
  #cat("Popular repositories saved to 'popular_repositories.csv'\n")
  
  # Return both tables in a list
  return(list(table_user=table_user, table_follow = table_follow, table_pop_repositories = table_pop_repositories))
  
  # Return the names of the CSV files
  return(list(user_info = "profile_information.csv", follow_info = "follow_info.csv", pop_repositories = "popular_repositories.csv"))
}



# Call the function with table_content as input
profile_info <- scrape_profile_info(profile_content)

# Check if the function returned valid output
if (!is.null(profile_info)) {
  # Print the data frame
  print(profile_info)
} else {
  print("No information found.")
}



write.csv(profile_info, "data/github_trending_output.csv")



# Read the CSV file
github_trending_output <- read.csv("data/github_trending_output.csv")

# View the structure of the data frame
str(github_trending_output)

# View the first few rows of the data frame
head(github_trending_output)

# Print the entire data frame
print(github_trending_output)




