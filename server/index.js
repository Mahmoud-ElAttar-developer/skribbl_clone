// const express = require("express");
// var http = require("http");
// const app = express();
// const port = process.env.PORT || 3000;
// var server = http.createServer(app);
// const mongoose = require("mongoose");
// const Room = require("./models/Room");
// var io = require("socket.io")(server, {
//   cors: {
//     origin: "*",
//   },
// });

// const getWord = require("./api/getWord");

// // middleware
// app.use(express.json());

// // Connect to MongoDB
// const DB = "mongodb+srv://melattar700_db_user:oStsRuplZgGOC3ri@cluster0.etjnqiu.mongodb.net/melattar700_db";

// mongoose
//   .connect(DB)
//   .then(() => {
//     console.log("Connection Successful!");
//   })
//   .catch((e) => {
//     console.log(e);
//   });

// io.on("connection", (socket) => {
//   console.log("connected");

//     // White board sockets
//   socket.on("paint", ({ details, roomName }) => {
//     io.to(roomName).emit("points", { details: details });
//   });

//     // Change color socket
//   socket.on("color-change", ({ color, roomName }) => {
//     io.to(roomName).emit("color-change", color);
//   });

//   // Stroke Width
//   socket.on("stroke-width", ({ value, roomName }) => {
//     io.to(roomName).emit("stroke-width", value);
//   });

//   // Clear Screen
//   socket.on("clean-screen", (roomName) => {
//     io.to(roomName).emit("clean-screen", "");
//   });

//     // Message and Guessing socket
//   socket.on(
//     "msg",
//     async ({
//       username,
//       msg,
//       word,
//       roomName,
//       guessedUserCtr,
//       totalTime,
//       timeTaken,
//     }) => {
//       try {
//         if (msg === word) {
//           let room = await Room.find({ name: roomName });
//           let userPlayer = room[0].players.filter(
//             (player) => player.nickname === username
//           );
//           if (timeTaken !== 0) {
//             userPlayer[0].points += Math.round((200 / timeTaken) * 10);
//           }
//           room = await room[0].save();
//           io.to(roomName).emit("msg", {
//             username: username,
//             msg: "Guessed it!",
//             guessedUserCtr: guessedUserCtr + 1,
//           });
//           socket.emit("closeInput", "");
//         } else {
//           io.to(roomName).emit("msg", {
//             username: username,
//             msg: msg,
//             guessedUserCtr: guessedUserCtr,
//           });
//         }
//       } catch (err) {
//         console.log(err.toString());
//       }
//     }
//   );

//     // Change turn
//   socket.on("change-turn", async (name) => {
//     try {
//       let room = await Room.findOne({ name });
//       let idx = room.turnIndex;
//       if (idx + 1 === room.players.length) {
//         room.currentRound += 1;
//       }
//       if (room.currentRound <= room.maxRounds) {
//         const word = getWord();
//         room.word = word;
//         room.turnIndex = (idx + 1) % room.players.length;
//         room.turn = room.players[room.turnIndex];
//         room = await room.save();
//         io.to(name).emit("change-turn", room);
//       } else {
//         io.to(name).emit("show-leaderboard", room.players);
//       }
//     } catch (err) {
//       console.log(err);
//     }
//   });

//   // Update score
//   socket.on("updateScore", async (name) => {
//     try {
//       const room = await Room.findOne({ name });
//       io.to(name).emit("updateScore", room);
//     } catch (err) {
//       console.log(err);
//     }
//   });







//   // CREATE GAME CALLBACK
//   socket.on("create-game", async ({ nickname, name, occupancy, maxRounds }) => {
//     try {
//       console.log("Creating room:", nickname, name);
//       const existingRoom = await Room.findOne({ name });
//       if (existingRoom) {
//         socket.emit("notCorrectGame", "Room with that name already exists!");
//         return;
//       }
//       let room = new Room();
//       const word = getWord();
//       room.word = word;
//       room.name = name;
//       room.occupancy = Number(occupancy);
//       room.maxRounds = Number(maxRounds);


//       let player = {
//         socketID: socket.id,
//         nickname,
//         isPartyLeader: true,
//       };
//       room.players.push(player);
//       room = await room.save();
//       socket.join(name);
//       console.log("Roomsaved:", room);
//       io.to(name).emit("updateRoom", room);
//     } catch (err) {
//       console.log(err);
//     }
//   });







//   // JOIN GAME CALLBACK
//   socket.on("join-game", async ({ nickname, name }) => {
//     try {
//       let room = await Room.findOne({ name });
//       if (!room) {
//         socket.emit("notCorrectGame", "Please enter a valid room name");
//         return;
//       }

//       if (room.isJoin) {
//         let player = {
//           socketID: socket.id,
//           nickname,
//         };
//         room.players.push(player);
//         socket.join(name);

//         if (room.players.length === room.occupancy) {
//           room.isJoin = false;
//         }
//         room.turn = room.players[room.turnIndex];
//         room = await room.save();
//         io.to(name).emit("updateRoom", room);
//       } else {
//         socket.emit(
//           "notCorrectGame",
//           "The game is in progress, please try again later!"
//         );
//       }
//     } catch (err) {
//       console.log(err);
//     }
//   });
// });

// server.listen(port, "0.0.0.0", () => {
//   console.log("Server started and running on port " + port);
// });











const express = require("express");
var http = require("http");
const app = express();
const port = process.env.PORT || 3000;
var server = http.createServer(app);
var io = require("socket.io")(server, {
  cors: {
    origin: "*",
  },
});
const getWord = require("./api/getWord");

// middleware
app.use(express.json());

// In-memory rooms storage (works anywhere without external DB port blocks)
let rooms = [];

io.on("connection", (socket) => {
  console.log("connected:", socket.id);

  // CREATE GAME CALLBACK
  socket.on("create-game", ({ nickname, name, occupancy, maxRounds }) => {
    try {
      const existingRoom = rooms.find((r) => r.name === name);
      if (existingRoom) {
        socket.emit("notCorrectGame", "Room with that name already exists!");
        return;
      }

      let player = {
        socketID: socket.id,
        nickname,
        isPartyLeader: true,
        points: 0,
      };

      let room = {
        word: getWord(),
        name: name,
        occupancy: Number(occupancy),
        maxRounds: Number(maxRounds),
        currentRound: 1,
        players: [player],
        isJoin: true,
        turn: player,
        turnIndex: 0,
      };

      rooms.push(room);
      socket.join(name);
      io.to(name).emit("updateRoom", room);
      console.log("Room created:", name);
    } catch (err) {
      console.log(err);
    }
  });

  // JOIN GAME CALLBACK
  socket.on("join-game", ({ nickname, name }) => {
    try {
      let room = rooms.find((r) => r.name === name);
      if (!room) {
        socket.emit("notCorrectGame", "Please enter a valid room name");
        return;
      }

      if (room.isJoin) {
        let player = {
          socketID: socket.id,
          nickname,
          isPartyLeader: false,
          points: 0,
        };
        room.players.push(player);
        socket.join(name);

        if (room.players.length === room.occupancy) {
          room.isJoin = false;
        }
        room.turn = room.players[room.turnIndex];
        io.to(name).emit("updateRoom", room);
        console.log("Player joined:", nickname, "to room:", name);
      } else {
        socket.emit(
          "notCorrectGame",
          "The game is in progress, please try again later!"
        );
      }
    } catch (err) {
      console.log(err);
    }
  });

  // White board sockets
  socket.on("paint", ({ details, roomName }) => {
    io.to(roomName).emit("points", { details: details });
  });

  // Change color socket
  socket.on("color-change", ({ color, roomName }) => {
    io.to(roomName).emit("color-change", color);
  });

  // Stroke Width
  socket.on("stroke-width", ({ value, roomName }) => {
    io.to(roomName).emit("stroke-width", value);
  });

  // Clear Screen
  socket.on("clean-screen", (roomName) => {
    io.to(roomName).emit("clean-screen", "");
  });

  // Message and Guessing socket
  socket.on(
    "msg",
    ({
      username,
      msg,
      word,
      roomName,
      guessedUserCtr,
      totalTime,
      timeTaken,
    }) => {
      try {
        if (msg === word) {
          let room = rooms.find((r) => r.name === roomName);
          if (room) {
            let userPlayer = room.players.find(
              (player) => player.nickname === username
            );
            if (userPlayer && timeTaken !== 0) {
              userPlayer.points += Math.round((200 / timeTaken) * 10);
            }
          }
          io.to(roomName).emit("msg", {
            username: username,
            msg: "Guessed it!",
            guessedUserCtr: guessedUserCtr + 1,
          });
          socket.emit("closeInput", "");
        } else {
          io.to(roomName).emit("msg", {
            username: username,
            msg: msg,
            guessedUserCtr: guessedUserCtr,
          });
        }
      } catch (err) {
        console.log(err.toString());
      }
    }
  );

  // Change turn
  socket.on("change-turn", (name) => {
    try {
      let room = rooms.find((r) => r.name === name);
      if (!room) return;
      let idx = room.turnIndex;
      if (idx + 1 === room.players.length) {
        room.currentRound += 1;
      }
      if (room.currentRound <= room.maxRounds) {
        room.word = getWord();
        room.turnIndex = (idx + 1) % room.players.length;
        room.turn = room.players[room.turnIndex];
        io.to(name).emit("change-turn", room);
      } else {
        io.to(name).emit("show-leaderboard", room.players);
      }
    } catch (err) {
      console.log(err);
    }
  });

  // Update score
  socket.on("updateScore", (name) => {
    try {
      const room = rooms.find((r) => r.name === name);
      if (room) {
        io.to(name).emit("updateScore", room);
      }
    } catch (err) {
      console.log(err);
    }
  });
});

server.listen(port, "0.0.0.0", () => {
  console.log("Server started and running on port " + port);
});
