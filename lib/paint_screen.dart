import 'dart:async';

import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skribbl_clone/final_leaderboard.dart';
import 'package:skribbl_clone/models/my_custom_painter.dart';
import 'package:skribbl_clone/models/touch_points.dart';
import 'package:skribbl_clone/waiting_lobby_screen.dart';
import 'package:skribbl_clone/widgets/player_scoreboard_drawer.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class PaintScreen extends StatefulWidget {
  final Map<String, String> data;
  final String screenFrom;

  const PaintScreen({super.key, required this.data, required this.screenFrom});

  @override
  State<PaintScreen> createState() => _PaintScreenState();
}

class _PaintScreenState extends State<PaintScreen> {
  // 1. Socket Connection & Room State
  late io.Socket _socket;
  Map dataOfRoom = {};
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // 2. Round Timer & Turn Control
  Timer? _timer;
  int start = 60;

  // 3. Canvas Drawing & Brush Properties
  List<TouchPoints?> points = [];
  StrokeCap strokeType = StrokeCap.round;
  Color selectedColor = Colors.black;
  double opacity = 1;
  double strokeWidth = 2;

  // 4. Secret Word, Guessing & Chat
  List<Widget> textBlankWidget = [];
  bool isTextInputReadOnly = false;
  int guessedUserCtr = 0;
  List<Map> messages = [];
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _controller = TextEditingController();

  // 5. Scoreboard & Final Leaderboard
  List<Map<String, dynamic>> scoreboard = [];
  bool isShowFinalLeaderboard = false;
  String winner = "";
  int maxPoints = 0;


  @override
  void initState() {
    super.initState();
    connect();
  }

  @override
  void dispose() {
    _socket.dispose();
    _timer?.cancel();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      key: scaffoldKey,
      drawer: PlayerScore(userData: scoreboard),
      backgroundColor: Colors.white,
      body: dataOfRoom.isNotEmpty
          ? dataOfRoom['isJoin'] != true
                ? !isShowFinalLeaderboard
                      ? Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: width,
                                  height: height * 0.55,
                                  child: GestureDetector(
                                    onPanUpdate: (details) {
                                      setState(() {
                                        points.add(
                                          TouchPoints(
                                            points: details.localPosition,
                                            paint: Paint()
                                              ..strokeCap = strokeType
                                              ..isAntiAlias = true
                                              ..color = selectedColor
                                                  .withValues(alpha: opacity)
                                              ..strokeWidth = strokeWidth,
                                          ),
                                        );
                                      });
                                      _socket.emit('paint', {
                                        'details': {
                                          'dx': details.localPosition.dx,
                                          'dy': details.localPosition.dy,
                                        },
                                        'roomName': widget.data['name'],
                                      });
                                    },
    
                                    onPanStart: (details) {
                                      _socket.emit('paint', {
                                        'details': {
                                          'dx': details.localPosition.dx,
                                          'dy': details.localPosition.dy,
                                        },
                                        'roomName': widget.data['name'],
                                      });
                                    },
                                    onPanEnd: (details) {
                                      _socket.emit('paint', {
                                        'details': null,
                                        'roomName': widget.data['name'],
                                      });
                                    },
                                    child: SizedBox.expand(
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(20),
                                        ),
                                        child: RepaintBoundary(
                                          child: CustomPaint(
                                            size: Size.infinite,
                                            painter: MyCustomPainter(
                                              pointsList: points,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        Icons.color_lens,
                                        color: selectedColor,
                                      ),
                                      onPressed: () {
                                        selectColor();
                                      },
                                    ),
                                    Expanded(
                                      child: Slider(
                                        min: 1.0,
                                        max: 10,
                                        label: "StrokeWidth $strokeWidth",
                                        activeColor: selectedColor,
                                        value: strokeWidth,
                                        onChanged: (double value) {
                                          Map map = {
                                            'value': value,
                                            'roomName': widget.data['name'],
                                          };
                                          _socket.emit('stroke-width', map);
                                          setState(() {
                                            strokeWidth = value;
                                          });
                                        },
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.layers_clear,
                                        color: selectedColor,
                                      ),
                                      onPressed: () {
                                        _socket.emit(
                                          'clean-screen',
                                          widget.data['name'],
                                        );
                                        setState(() {
                                          points.clear();
                                        });
                                      },
                                    ),
                                  ],
                                ),
                                dataOfRoom['turn'] != null
                                    ? dataOfRoom['turn']['nickname'] !=
                                              widget.data['nickname']
                                          ? Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: textBlankWidget,
                                            )
                                          : Center(
                                              child: Text(
                                                dataOfRoom['word'],
                                                style: const TextStyle(
                                                  fontSize: 30,
                                                ),
                                              ),
                                            )
                                    : Container(),
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.3,
                                  child: ListView.builder(
                                    controller: _scrollController,
                                    shrinkWrap: true,
                                    itemCount: messages.length,
                                    itemBuilder: (context, index) {
                                      var msg = messages[index].values;
                                      return ListTile(
                                        title: Text(
                                          msg.elementAt(0),
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 19,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: Text(
                                          msg.elementAt(1),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 16,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                            dataOfRoom['turn'] != null
                                ? dataOfRoom['turn']['nickname'] !=
                                          widget.data['nickname']
                                      ? Align(
                                          alignment: Alignment.bottomCenter,
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 20,
                                            ),
                                            child: TextField(
                                              readOnly: isTextInputReadOnly,
                                              controller: _controller,
                                              onSubmitted: (value) {
                                                if (value.trim().isNotEmpty) {
                                                  Map map = {
                                                    'username':
                                                        widget.data['nickname'],
                                                    'msg': value.trim(),
                                                    'word': dataOfRoom['word'],
                                                    'roomName':
                                                        widget.data['name'],
                                                    'guessedUserCtr':
                                                        guessedUserCtr,
                                                    'totalTime': 60,
                                                    'timeTaken': 60 - start,
                                                  };
                                                  _socket.emit('msg', map);
                                                  _controller.clear();
                                                }
                                              },
                                              autocorrect: false,
                                              decoration: InputDecoration(
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  borderSide: const BorderSide(
                                                    color: Colors.transparent,
                                                  ),
                                                ),
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                      borderSide:
                                                          const BorderSide(
                                                            color: Colors
                                                                .transparent,
                                                          ),
                                                    ),
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 16,
                                                      vertical: 14,
                                                    ),
                                                filled: true,
                                                fillColor: const Color(
                                                  0xffF5F5FA,
                                                ),
                                                hintText: 'Your Guess',
                                                hintStyle: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              textInputAction:
                                                  TextInputAction.done,
                                            ),
                                          ),
                                        )
                                      : Container()
                                : Container(),
                          ],
                        )
                      : FinalLeaderboard(scoreboard: scoreboard, winner: winner)
                : WaitingLobbyScreen(
                    lobbyName: dataOfRoom['name'],
                    noOfPlayers: dataOfRoom['players'].length,
                    occupancy: dataOfRoom['occupancy'],
                    players: dataOfRoom['players'],
                  )
          : const Center(child: CircularProgressIndicator()),
      floatingActionButton: Container(
        margin: const EdgeInsets.only(bottom: 30),
        child: FloatingActionButton(
          onPressed: () {},
          elevation: 7,
          backgroundColor: Colors.white,
          child: Text(
            '$start',
            style: const TextStyle(color: Colors.black, fontSize: 22),
          ),
        ),
      ),
    );
  }

  void selectColor() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Color'),
        content: SingleChildScrollView(
          child: BlockPicker(
            pickerColor: selectedColor,
            onColorChanged: (color) {
              String valueString = color.toARGB32().toRadixString(16);
              Map map = {'color': valueString, 'roomName': widget.data['name']};
              _socket.emit('color-change', map);
              setState(() {
                selectedColor = color;
              });
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void renderTextBlank(String text) {
    textBlankWidget.clear();
    for (int i = 0; i < text.length; i++) {
      textBlankWidget.add(const Text('_', style: TextStyle(fontSize: 30)));
    }
  }

  void startTimer() {
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(oneSec, (Timer time) {
      if (start == 0) {
        _socket.emit('change-turn', dataOfRoom['name']);
        setState(() {
          _timer!.cancel();
        });
      } else {
        setState(() {
          start--;
        });
      }
    });
  }
    void connect() {
    _socket = io.io('http://10.32.238.65:3000', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });
    _socket.connect();

    // listen to socket
    _socket.onConnect((data) {
      debugPrint('connected!');

      if (widget.screenFrom == 'createRoom') {
        _socket.emit('create-game', widget.data);
      } else {
        _socket.emit('join-game', widget.data);
      }

      _socket.on('points', (point) {
        if (point['details'] != null) {
          setState(() {
            points.add(
              TouchPoints(
                points: Offset(
                  (point['details']['dx']).toDouble(),
                  (point['details']['dy']).toDouble(),
                ),
                paint: Paint()
                  ..strokeCap = strokeType
                  ..isAntiAlias = true
                  ..color = selectedColor.withValues(alpha: opacity)
                  ..strokeWidth = strokeWidth,
              ),
            );
          });
        } else {
          setState(() {
            points.add(null);
          });
        }
      });
      _socket.on('color-change', (colorString) {
        int value = int.parse(colorString, radix: 16);
        Color otherColor = Color(value);
        setState(() {
          selectedColor = otherColor;
        });
      });

      _socket.on('stroke-width', (value) {
        setState(() {
          strokeWidth = value.toDouble();
        });
      });

      _socket.on('clean-screen', (data) {
        setState(() {
          points.clear();
        });
      });
      _socket.on('msg', (msgData) {
        setState(() {
          messages.add(msgData);
          guessedUserCtr = msgData['guessedUserCtr'];
        });
        if (guessedUserCtr == dataOfRoom['players'].length - 1) {
          _socket.emit('change-turn', dataOfRoom['name']);
        }
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 40,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
        );
      });

      _socket.on('closeInput', (_) {
        _socket.emit('updateScore', widget.data['name']);
        setState(() {
          isTextInputReadOnly = true;
        });
      });

      _socket.on('change-turn', (data) {
        String oldWord = dataOfRoom['word'];
        showDialog(
          context: context,
          builder: (context) {
            Future.delayed(const Duration(seconds: 3), () {
              setState(() {
                dataOfRoom = data;
                renderTextBlank(data['word']);
                isTextInputReadOnly = false;
                guessedUserCtr = 0;
                start = 60;
                points.clear();
              });
              if (context.mounted) {
                Navigator.of(context).pop();
              }

              _timer!.cancel();
              startTimer();
            });
            return AlertDialog(title: Center(child: Text('Word was $oldWord')));
          },
        );
      });

      _socket.on('updateRoom', (roomData) {
        setState(() {
          renderTextBlank(roomData['word']);
          dataOfRoom = roomData;
        });
        if (roomData['isJoin'] != true) {
          startTimer();
        }
        scoreboard.clear();
        for (int i = 0; i < roomData['players'].length; i++) {
          setState(() {
            scoreboard.add({
              'username': roomData['players'][i]['nickname'],
              'points': roomData['players'][i]['points'].toString(),
            });
          });
        }
      });

      _socket.on('notCorrectGame', (data) {
        if (context.mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(data)));
        }
      });

      _socket.on('updateScore', (roomData) {
        scoreboard.clear();
        for (int i = 0; i < roomData['players'].length; i++) {
          setState(() {
            scoreboard.add({
              'username': roomData['players'][i]['nickname'],
              'points': roomData['players'][i]['points'].toString(),
            });
          });
        }
      });

      _socket.on('show-leaderboard', (roomPlayers) {
        scoreboard.clear();
        for (int i = 0; i < roomPlayers.length; i++) {
          setState(() {
            scoreboard.add({
              'username': roomPlayers[i]['nickname'],
              'points': roomPlayers[i]['points'].toString(),
            });
          });
          if (maxPoints < int.parse(scoreboard[i]['points'])) {
            winner = scoreboard[i]['username'];
            maxPoints = int.parse(scoreboard[i]['points']);
          }
        }
        setState(() {
          _timer!.cancel();
          isShowFinalLeaderboard = true;
        });
      });
    });
  }
}
