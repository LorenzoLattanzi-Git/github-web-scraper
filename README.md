# GitHub Scraper

This project contains R scripts for scraping GitHub repositories by **topics**, **trending**, or **search queries**. It uses `rvest`, `httr`, and `tidyverse` for web scraping and data manipulation. Results are saved as CSV files.  

This work was chosen as an individual project for the **Strategic and Competitive Intelligence** exam of the Master of Science in **Data Science and Business Informatics** degree program at the University of Pisa.

---

## Libraries

- `rvest` – web scraping  
- `httr` – HTTP requests  
- `stringr` – string handling  
- `tidyverse` – data manipulation  

---

## Usage

1. Make sure all scripts are in the project folder:  

- mainquery.R
- searchbarquery.R
- topicquery.r 
- trendingquery.R  


2. All CSV outputs will be saved in the existing `Data/` folder.  
3. Open and run `mainquery.R`.  
4. Follow prompts to choose: `topic`, `trending`, or `search`.  

---

## Scripts Overview

### `searchbarquery.R`
- Scrapes GitHub repositories from a search query.  
- Output: `data/github_search_output.csv`  

### `topicquery.r`
- Scrapes repositories for selected topics.  
- Output: `data/github_topic_output.csv`  

### `trendingquery.R`
- Scrapes trending repositories and user profile info.  
- Output: `data/github_trending_output.csv`, `profile_information.csv`, `follow_information.csv`, `popular_repositories.csv`  

---

## Data

All CSV outputs are saved in the `data/` folder:

- `github_search_output.csv` – search query results  
- `github_topic_output.csv` – topic-based repositories  
- `github_trending_output.csv` – trending repositories  
- `profile_information.csv` – user profiles  
- `follow_information.csv` – followers/following  
- `popular_repositories.csv` – popular repositories per user  

