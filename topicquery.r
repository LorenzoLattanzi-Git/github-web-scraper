#install.packages(c('tidyverse', 'rvest', 'httr','shiny))

list.of.packages <- c('tidyverse', 'rvest', 'httr')
new.packages <- list.of.packages[!(list.of.packages %in% installed.packages()[,"Package"])]
if(length(new.packages)) install.packages(new.packages)

if (!require("stringr")) {
  install.packages("stringr")
}


library(tidyverse)
library(rvest)
library(httr)





page_url = "https://github.com/topics"




# Function to load more topics
load_more_topics <- function(session) {
  # Find the "Load more" form
  load_more_form <- session %>%
    html_node("form.ajax-pagination-form") %>%
    html_form()
  
  # Submit the form
  session <- session_submit(session, form = load_more_form)
  
  return(session)
}

# Function to scrape topics and prompt for loading more
scrape_topic_options <- function(page_url) {
  # Initialize session with URL
  session <- session(url = page_url)
  
  # Read the HTML content of the session
  page_content <- read_html(session)
  
  
  # Extract page title
  page_title <- page_content %>%
    html_element(xpath = "/html/body/div[1]/div[4]/main/div[4]/div[1]/h2") %>%
    html_text()
  
  # Print the page title
  print(page_title)
  
  # Extract topic options
  options_topics <- page_content %>%
    html_elements(xpath = "/html/body/div[1]/div[4]/main/div[4]/div[1]/div/div[a]/a/p[1]") %>%
    html_text()
  
  if (length(options_topics) > 0) {
    # Convert topic options to lowercase and remove newline characters
    options_clean <- gsub("\\s*\\n\\s*|#", "", tolower(options_topics))
    
    # Print the cleaned options
    print(options_clean)
  } else {
    print("No elements selected with the provided XPath.")
  }
  
  # Prompt user to load more topics
  #load_more <- tolower(readline(prompt = "Would you like to load more topics? (yes/no): "))
  
  # If user wants to load more topics, submit the form
  #if (load_more %in% c("yes", "y")) {
    # Find the "Load more" form
    #load_more_form <- page_content %>%
      #html_node("form.ajax-pagination-form") %>%
      #html_form()
    
    # Submit the form
    #session <- session_submit(session, form = load_more_form)
  #} else {
    #print("Exiting...")
  #}
}

# Scrape topic options
scrape_topic_options(page_url)









#MAPPING TOPIC_NAME WITH TOPIC_URL
#Find URL for each topic
# Extract the href attributes of the corresponding <a> tags
extract_topic_mapping <- function(page_content, options_topics) {
  # Extract the href attributes of the corresponding <a> tags
  topic_hrefs <- page_content %>%
    html_nodes(xpath="/html/body/div[1]/div[4]/main/div[4]/div[1]/div/div") %>%
    html_node("a") %>%
    html_attr("href")
  
  # Print the extracted href values
  if (length(topic_hrefs) > 0) {
    # Remove '/topics/' from each URL and store the remaining part in a list
    topic_url_names <- gsub("^/topics/", "", topic_hrefs)
    print(topic_url_names)
  } else {
    print("No elements selected with the provided XPath.")
    return(NULL)
  }
  
  # Create a mapping between topic names and href values
  topic_name_mapping <- data.frame(name = options_topics, href = topic_url_names)
  
  # Print the extracted topic mapping
  #print(topic_name_mapping)
  
  return(topic_name_mapping)
}





  
# Function to get href from name
get_href_from_name <- function(input_name) {
  # Search for input name in the name column
  index <- match(tolower(input_name), tolower(topic_name_mapping$name))
  
  # If input name is found, return the corresponding href
  if (!is.na(index)) {
    return(topic_name_mapping$href[index])
  } else {
    return(NULL)  # Return NULL if input name is not found
  }
}


# Example usage
input_name <- readline(prompt = "Enter topic name: ")
href_value <- get_href_from_name(input_name)

if (!is.null(href_value)) {
  cat("Corresponding href:", href_value, "\n")
} else {
  cat("Topic not found!\n")
}







#CREATE DYNAMIC URL 
dynamic_url <- paste0(page_url, "/", href_value)


# send request
post_response <- GET(
                 url = dynamic_url,
                 body = user_data,
                 encode = "form",
                 )



print(post_response$status_code)


#restituisce tutto l'article della repository
#html_elements(xpath="/html/body/div[1]/div[4]/main/div[2]/div[2]/div/div[1]/article") %>%

table_content <- content(post_response)

scrape_repository_info <- function(table_content) {
  # Extract author names
  author_topic_name <- table_content %>%
    html_elements(xpath="/html/body/div[1]/div[4]/main/div[2]/div[2]/div/div[1]/article/div/div/div/h3/a[1]") %>%
    html_text()
  
  # Extract repository names
  repositories_topic_name <- table_content %>%
    html_elements(xpath="/html/body/div[1]/div[4]/main/div[2]/div[2]/div/div[1]/article/div/div/div/h3/a[2]") %>%
    html_text()
  
  # Extract number of stars
  num_star <- table_content %>%
    html_elements(xpath="/html/body/div[1]/div[4]/main/div[2]/div[2]/div/div[1]/article/div/div/div[2]/div/a/span[2]") %>%
    html_text()
  
  # Check if all elements are non-empty
  if (length(author_topic_name) == 0 || length(repositories_topic_name) == 0 || length(num_star) == 0) {
    print("No elements selected with the provided XPath.")
    return(NULL)
  }
  
  # Clean and preprocess data
  author_topic_name <- gsub("\\s*\\n\\s*|#", "", tolower(author_topic_name))
  repositories_topic_name <- gsub("\\s*\\n\\s*|#", "", tolower(repositories_topic_name))
  num_star <- gsub("\\s*\\n\\s*|#", "", tolower(num_star))
  
  # Add an empty string as the first element in the vectors
  author_topic_name <- c("", author_topic_name)
  repositories_topic_name <- c("", repositories_topic_name)
  num_star <- c("", num_star)
  
  # Create data frame
  table_topic_repository <- data.frame(Author_Name = author_topic_name, Repositories_Title = repositories_topic_name, Num_Star = num_star)
  
  return(table_topic_repository)
}


# Call the function with table_content as input
repository_info <- scrape_repository_info(table_content)

# Check if the function returned valid output
if (!is.null(repository_info)) {
  # Print the data frame
  print(repository_info)
} else {
  print("No repository information found.")
}



write.csv(repository_info, "data/github_topic_output.csv")



# Read the CSV file
github_topic_output <- read.csv("data/github_topic_output.csv")

# View the structure of the data frame
str(github_topic_output)

# View the first few rows of the data frame
head(github_topic_output)

# Print the entire data frame
print(github_topic_output)


