#Used before File Ceaation - Copied from Console
getwd()
dir.create("question_1_sdtm")
dir.create("question_2_adam")
dir.create("question_3_tlg")
dir.create("comments")
file.create("comments/development_log")
file.create("comments/development_log.md")
file.create("comments/console_commands.R")
file.remove("comments/development_log")
file.edit("comments/console_commands.R")

#Commands Used After Console
#===========================================
#   Git Repository Initialization
#============================================

#Check Directory
getwd()

#Checking  project strcture
list.files(recursive = TRUE, all.files = TRUE)

#Check repository Status
system("git status")

#Initialize Git Rep
system("git init -b main")

#Verify git initialization
system("git status")

#Configure Identity
system('git config user.name "arumclinton"')
system('git config user.name "arumclinton@gmail.com"')

#ReadMe file
file.create("README.md")
file.edit("README.md")

# Configure .gitignore
write(
  c(
    ".Rproj.user/",
    ".Rhistory",
    ".Rdata",
    ".Ruserdata",
    ".Renviron",
    ".env"
  ),
  file = ".gitignore",
  append=TRUE
)

#Check
system("git status")

# Add files on Empty folders so Git can Track
file.create("question_1_sdtm/01_create_ds_domain.R")
file.create("question_2_adam/create_adsl.R")
file.create("question_3_tlg/01_create_ae_summary_table.R")
file.create("question_3_tlg/02_create_visualization.R")

#Check 
system("git status")

#Stage and commit the files
system("git add .")
system("git status")
system('git commit -m "Initialize coding assessment project skeleton"')

#Errorof author not found so corrected this - Initially had as user.name
system('git config user.email "arumclinton@gmail.com"')

#Recommit
system('git commit -m "Initialize coding assessment project skeleton"')
system("git status")

#Check Branch and Connect to Github
system("git branch")

#Connect to remote Repository
system("git remote add origin https://github.com/arumclinton/coding-assessment.git")

#Verify connection
system("git remote -v")


#Push initial skeleton
system("git push -u origin main")


#Verify repository status
system("git status")

#Check user
system("git config user.name")
system("git config user.email")
#Couldnt Work/Push - Generated new tokens through Developer settings
#Push through terminal this time


#Creating Faeture Branch for Question 1
system("git status")
system("git pull --ff-only origin main")

#Create Question 1 Branch
system("git switch -c feature/question-01-sdtm")
system("git branch")

#Checking R version
R.version.string  #4.6.2

#Qeestion 1 Packages
install.packages(
  c(
    "sdtm.oak",
    "pharmaverseraw",
    "dplyr",
    "tidyr",
    "stringr",
    "testthat"
  )
)


#Variables needed
# 1. STUDYID, plus 11 more
#Reviewed aCRF and AE available from https://pharmaverse.github.io/examples/
ds_raw <- pharmaverseraw::ds_raw
View(ds_raw)

#save these under question 1 file
getwd()
file.edit("question_1_sdtm/01_create_ds_domain.R")

#Create a metadata directory to have the ct document - Downloaded from phramaverse
  #https://github.com/pharmaverse/examples/blob/main/metadata/sdtm_ct.csv 

dir.create(
  "question_1_sdtm/metadata"
)

#Downloaded then Uploaded using GUI

# Applied Decode, For the three not available in the study_ct,
#One obtained from CDISC and other mapped

#Derriving VISIT amd VISITNUM. We use assign CT because ofthe study file - 
#Differnt from traditional practive
# Derived remaining vars and generate log through terminal.
# Rscript question_1_sdtm/01_create_ds_domain.R > question_1_sdtm/01_create_ds_domain.log 2 >&1
# Check for complete execution using echo $?

#Check generated log
log_file <- "question_1_sdtm/01_create_ds_domain.log"
file.exists(log_file)
file.info(log_file)$size
length(readLines(log_file))

# Review Errors and Warnings
grep(
  "error|warning",
  readLines(log_file),
  ignore.case = TRUE,
  value = TRUE
)


#Review log
#tail -n 30 question_1_sdtm/01_create_ds_domain_log

# Finalizing on 
system("git branch")
system("git status")

#Add  Commit Question 1
system("git add question_1_sdtm/01_create_ds_domain.log")
system("git add question_1_sdtm/ds.csv")
system("git add question_1_sdtm/metadata")


system('git commit -m "Complete Question 1 - SDTM DS Domain creation and validation" ')
system("git status")

# Stage required files
system("git add question_1_sdtm/")

#Unstage excluded files
system("git restore --staged README.md")
system("git restore --staged comments/console_commands.R")
system("git restore --staged comments/development_log.md")

#Check
system("git status")


#Push
system("git push -u origin feature/question-01-sdtm")
system("git branch -vv")

# Question 2

# Move to a different Branch
system("git branch")
system("git status")

# Pereserve the ongoing documentation
system('git stash push -m "Ongoing assessment documentation" -- README.md comments/development_log.md comments/console_commands.R ')

#Verify
system("git stash list")
system("git status")

#Switch to main and synchronize
system("git switch main")
system("git status")

#Synchronize
system("git pull --ff-only origin main")

#Verify
system("git log --oneline -5")

#  Create Qn two Feature Branch



file.edit("question_2_adam/create_adsl.R")
#==============================================
# Program: 01_create_ds_domain
# Purpose: Create SDTM Disposition (DS) domain
#==============================================

# Verify branch and directory
getwd()
system("git branch")



# Switch branch 
system("git switch -c feature/question-02-adam")
system("git branch")
system("git status")
#Restore documentation
system("git stash pop")

# Question 2 Development Done - Documented in R file
system("git branch")
system("git status")
system("git add question_2_adam/")
system("git diff --cached --name-only")
system("git status")

file.edit("comments/development_log.md")
system('git commit -m "Complete Question 2 - ADaM ADSL dataset creation and validation"')
gitcreds::gitcreds_set()

#Token
#xxxxxxxxx - Cant be sored in the file

# Synchronize Main after merging
system("git switch main")
system("git pull --ff-only origin main")
system("git status")

# QUESTION 3
system("git switch -c feature/question-03-tlg")
system("git status")

#Check/Create Qn 3 files and directories
file.edit("question_3_tlg/01_create_ae_summary_table.R")


#rm -rf /cloud/lib/x86_64-pc-linux-gnu-library/4.6/00LOCK-pharmaverseadam 
installed.packages("pharmaverseadam")
# There was a lock - Had to restart Session to reset

#Question 3 - Visualization part
file.edit("question_3_tlg/02_create_visualization.R")
#After programming  The labels oerlapping the graph so had to relabel. Though 
#About creating another variable ut found out more efficient ay through ggplot
# Adjust the size of plot text to improve appearance 

# Save Log and commit Question Three files
system("git status")

# Add all the new files(Including the initial files befroe improvements
# These initial files were created under comments folder)
 
# Logs for the two files
#Rscript question_3_tlg/02_create_visualization.R > xxx
#Output Files
files_to_add <- c("question_3_tlg/ae_severity_by_treatment.png",
                   "question_3_tlg/ae_summary_table.html",
                   "question_3_tlg/top_10_adverse_events.png"
    
                   
                   )
# Stage
system2("git", c("add", "--", files_to_add))
system("git status --short") 
system2("git", c("diff", "--cached", "--name-only"))

#Commit all including the R files
system2("git", c("add", "--", "question_3_tlg"))
system('git commit -m "Complete Question 3 AE reporting deliverables"') 

system("git status")
# Run Git Credentials and use Token
system("git push --verbose --progress -u origin feature/question-03-tlg")

#Synchromize main
system("git switch main")
system("git pull --ff-only origin main")

# Commit Draft comment/Documentation folders
system("git status")
system2("git", c("add", "--", "comments"))
system('git commit -m "Draft Commit - Free Posit plan expires in 48 hrs"')

# Completed QN 4 on Python - Update README file to combine updates
getwd()
file.edit("README.md")
file.edit("comments/development_log.md")
getwd()