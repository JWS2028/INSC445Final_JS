# INSC445Final_JS
INSC 445 Final project

I used Windows 11, VSCode, postgres 19, postgressql 42.7.4 jar, and GitBash
I downloaded the jar from here https://jdbc.postgresql.org/download/

If postgres doesn't work, you may not have it in your system path.

Roles:
Refs: Updates match scores. Cannot see anti-cheat logs or payouts.
Auditors: Reads/writes anti-cheat logs and flags players. Cannot issue payouts.
Admins: Sees player legal/tax info and issues payouts (unless player is flagged).

You have to make a .env file to run it. I added a .env.example. You just have to copy that into your .env and you can change the passwords if you want when you copy it over.



-----------------------------------------------------------------------------------------


Then you can open a terminal in the project. I used GitBash for the terminal.

Run these lines to set up and build the database the project.

/* Where it says 19, you have to put the version of postgres that you are running *\

/* You only need the first line if psql command is not found *\

export PATH="$PATH:/c/Program Files/PostgreSQL/19/bin"

export PGPASSWORD='your-postgres-admin-password'
set -a; source .env; set +a


createdb -h localhost -U postgres league

psql -h localhost -U postgres -d league -v ON_ERROR_STOP=1 -f sql/setup.sql

psql -h localhost -U postgres -d league -v ON_ERROR_STOP=1 -f sql/data.sql

psql -h localhost -U postgres -d league -v ON_ERROR_STOP=1 \

  -v referee_pw="$LEAGUE_PW_REFEREE" -v auditor_pw="$LEAGUE_PW_AUDITOR" \
  
  -v admin_pw="$LEAGUE_PW_ADMIN" -f sql/roles.sql

If this block of code is good you should see a bunch of GRANT and other things like CREATE TABLE and INSERT

Setup.sql creates the tables

Data.sql makes sample data to test with

Roles.sql makes the roles and gives the permisions

--------------------------------------------------------------------------------------------------------



Run these commands to compile the code

mkdir -p bin

javac -cp "lib/*" -d bin src/league/*.java

---------------------------------------------------------------------------------------


Run these commands next to start up the program. Run the lines seperatly.

set -a; source .env; set +a

run() { java -cp "bin;lib/*" league.Main "$@"; }

-------------------------------------------------------------------------------------------


There are 2 commands I made but you need to have the role before them:

`run search <table> <column> <value>`

`run add <table> column=value column=value`

An example of a command would be `DB_ROLE=referee search matches status PENDING`

If you use a role that is not allowed access to the table, it will be rejected


The file `.github/workflows/ci.yml` creates a test database, executes the setup scripts, builds the Java code, and runs a sample query. The database password comes from only in the repository secret `DB_PASSWORD`.


---------------------------------------------------------------------------------------------------------------


If you need to restart or you are retesting run these lines of code:

Open a new terminal then do the following. Run the blocks seperatly.

-----

bind 'set enable-bracketed-paste off'

export PATH="$PATH:/c/Program Files/PostgreSQL/19/bin"

export PGPASSWORD='YOUR-POSTGRES_PASSWORD'

set -a; source .env; set +a

run() { java -cp "bin;lib/*" league.Main "$@"; }

----

psql -h localhost -U postgres -c "DROP DATABASE IF EXISTS league;"

psql -h localhost -U postgres -c "DROP ROLE IF EXISTS league_referee, league_auditor, league_admin;"

-----------------------------------------------------------------------------------------------------------------------
End of reseting

Errors: if you get these errors there is a fix next to them

`psql: command not found` = Run this command. export PATH="$PATH:/c/Program Files/PostgreSQL/19/bin"

`Could not find or load main class` = Run the compile step again

`password authentication failed` = The role does not exist yet or it is different in the .env file. Run the roles.sql again

`Missing required setting` = Run this command to fix it. Run `set -a; source .env; set +a`

`role "league_referee" already exists` = The roles stay after it has been droped. Run `psql -h localhost -U postgres -c "DROP ROLE IF EXISTS league_referee, league_auditor, league_admin;"` after dropping the database, then rebuild the database

`password authentication failed for user "postgres"` = Your PostgresSQL admin password or username is diffrent. Change `PGPASSWORD` and `-U postgres`

`javac: command not found` = Install the JDK

If the passwords from env don't work after creating them, run: `sed -i 's/\r$//' .env` then rebuild the database












