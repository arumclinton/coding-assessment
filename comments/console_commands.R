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


#PythoN Assignment
#Load 
install.packages("pharmaversesdtm")
library(pharmaversesdtm)
ae<-pharmaversesdtm::ae
View(ae)

# Export as adae CSV file
write.csv(ae, file ="question_4_python/adae.csv" )

