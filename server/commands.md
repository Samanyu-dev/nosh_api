TESTING:

Run:
cd server
npm install
node index.js ( in one terminal )

Test Locally:
curl "http://localhost:3000/search?q=turmeric%20powder&num=5" | jq


Run Flutter:
flutter pub get
flutter run ( in another terminal )

check logs folder in server after every use in the flutter frontend and if you use the curl command on the terminal 

AND PLEASE USE THE COMMAND : nvm install 20                                               
nvm use 20

somehow the node is working on version 20 or maybe >18, cause my current version is 18