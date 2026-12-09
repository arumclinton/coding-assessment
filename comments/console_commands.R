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
system('git config user.name "Clinton Arum"')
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
file.create("question_1_sdtm")
file.create("question_2_adam")
file.create("question_3_tlg")
