import 'dart:convert';

import 'package:pwork2_sea_battle/pwork2_sea_battle.dart' as pwork2_sea_battle;
import "dart:io";

List<List<String>> emptyfield = [
  [" ", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
  ["1", "~", "~", "~", "~", "~", "~", "~", "~", "~", "~"],
  ["2", "~", "~", "~", "~", "~", "~", "~", "~", "~", "~"],
  ["3", "~", "~", "~", "~", "~", "~", "~", "~", "~", "~"],
  ["4", "~", "~", "~", "~", "~", "~", "~", "~", "~", "~"],
  ["5", "~", "~", "~", "~", "~", "~", "~", "~", "~", "~"],
  ["6", "~", "~", "~", "~", "~", "~", "~", "~", "~", "~"],
  ["7", "~", "~", "~", "~", "~", "~", "~", "~", "~", "~"],
  ["8", "~", "~", "~", "~", "~", "~", "~", "~", "~", "~"],
  ["9", "~", "~", "~", "~", "~", "~", "~", "~", "~", "~"],
  ["0", "~", "~", "~", "~", "~", "~", "~", "~", "~", "~"],
];

class TypeOfship {
  int amountlife = 0;
  String Type = "";
}

void main(List<String> arguments) {
  game_with_human();
}

void view(List<List<String>> matrix, List<List<String>> matrix2) {
  List<List<String>> matrixF = [
    [
      " ",
      "1",
      "2",
      "3",
      "4",
      "5",
      "6",
      "7",
      "8",
      "9",
      "0",
      "   ",
      "1",
      "2",
      "3",
      "4",
      "5",
      "6",
      "7",
      "8",
      "9",
      "0",
    ],
    ["1"],
    ["2"],
    ["3"],
    ["4"],
    ["5"],
    ["6"],
    ["7"],
    ["8"],
    ["9"],
    ["0"],
    [
      " ",
      "1",
      "2",
      "3",
      "4",
      "5",
      "6",
      "7",
      "8",
      "9",
      "0",
      "   ",
      "1",
      "2",
      "3",
      "4",
      "5",
      "6",
      "7",
      "8",
      "9",
      "0",
    ],
    ["     ", "вы", "    ", "   ", "   ", "враг", "   "],
  ];
  for (int i = 1; i <= matrix.length - 1; i++) {
    for (int j = 1; j <= matrix[i].length - 1; j++) {
      matrixF[i].add(matrix[i][j]);
    }
    matrixF[i].add("  ");
    int x = i;
    if (x == 10) {
      x = 0;
    }
    matrixF[i].add(x.toString());

    for (int j = 1; j <= matrix2[i].length - 1; j++) {
      if (matrix2[i][j] == "К") {
        matrix2[i][j] = "~";
      }
      matrixF[i].add(matrix2[i][j]);
    }
    x = i;
    if (x == 10) {
      x = 0;
    }
    matrixF[i].add(x.toString());
  }
  matrixF.forEach((row) {
    row.forEach((action) {
      if (action == "~") {
        stdout.write('\x1B[34m$action\x1B[0m');
      } else if (action == "-") {
        stdout.write('\x1B[37m$action\x1B[0m');
      } else if (action == "Ш" ||
          action == "Э" ||
          action == "К" ||
          action == "Л") {
        stdout.write('\x1B[32m$action\x1B[0m');
      } else if (action == "У") {
        stdout.write('\x1B[31m$action\x1B[0m');
      } else {
        stdout.write('\x1B[33m$action\x1B[0m');
      }
    });
    print("");
  });
}

void game_with_human() {
  List<List<String>> allyfield = [];
  List<List<String>> enemyfield = [];
  print("Игрок 1, расположите свои корабли");
  allyfield = place_fleet();
  print("Игрок 2, расположите свои корабли");
  enemyfield = place_fleet();

  while (true) {
    enemyfield = player_turn(allyfield, enemyfield, "1");
    allyfield = player_turn(enemyfield, allyfield, "1");
  }
}

List<List<String>> player_turn(
  List<List<String>> allyfield,
  List<List<String>> enemyfield,

  String player,
) {
  print("\x1B[2J\x1B[0;0H");
  print("Игрок " + player + ", ваш ход");
  String? answer = stdin.readLineSync(encoding: utf8);
  view(allyfield, enemyfield);
  List<int> coords = [];
  while (true) {
    print(
      "Введите координаты выстрела в формате номер столбеца потом номер строки без пробелов",
    );
    String? a = stdin.readLineSync(encoding: utf8);
    if (a != null) {
      if (int.tryParse(a) != null) {
        List<String> singleWord = (a!.trim().split(""));

        singleWord.forEach((x) {
          int y = int.parse(x);
          if (y == 0) {
            y = 10;
          }
          coords.add(y);
        });

        if (enemyfield[coords[0]][coords[1]] == "~") {
          enemyfield[coords[0]][coords[1]] = "-";
          return enemyfield;
        } else if (enemyfield[coords[0]][coords[1]] == "Ш" ||
            enemyfield[coords[0]][coords[1]] == "Э" ||
            enemyfield[coords[0]][coords[1]] == "К" ||
            enemyfield[coords[0]][coords[1]] == "Л") {
          enemyfield = check_ship(enemyfield, coords);
          enemyfield[coords[0]][coords[1]] = "У";
          if (check_no_fleet(enemyfield)) {
            win(player);
          }
          return enemyfield;
        }
      }
    }
    print("Неверный ввод");
  }
}

void win(String player) {
  print("Победил " + player);
  game_with_human();
}

List<List<String>> check_ship(List<List<String>> field, List<int> coords) {
  if (field[coords[0]][coords[1]] == "Ш") {
    field = destroy_ship(field, coords);
    return field;
  }

  if (field[coords[0]][coords[1]] == "Э") {
    if (field[coords[0]--][coords[1]] == "У") {
      field = destroy_ship(field, coords);
      coords[0]--;
      field = destroy_ship(field, coords);
      return field;
    }
    if (field[coords[0] + 1][coords[1]] == "У") {
      field = destroy_ship(field, coords);
      coords[0]++;
      field = destroy_ship(field, coords);
      return field;
    }
    if (field[coords[0]][coords[1] + 1] == "У") {
      field = destroy_ship(field, coords);
      coords[1]++;
      field = destroy_ship(field, coords);
      return field;
    }
    if (field[coords[0]][coords[1] - 1] == "У") {
      field = destroy_ship(field, coords);
      coords[1]--;
      field = destroy_ship(field, coords);
      return field;
    }

    if (field[coords[0]][coords[1]] == "К") {
      if (field[coords[0] - 1][coords[1]] == "У" &&
          field[coords[0] - 2][coords[1]] == "У") {
        field = destroy_ship(field, coords);
        coords[0]--;
        field = destroy_ship(field, coords);
        coords[0] = coords[0] - 2;
        field = destroy_ship(field, coords);
        return field;
      }
      if (field[coords[0] + 1][coords[1]] == "У" &&
          field[coords[0] + 2][coords[1]] == "У") {
        field = destroy_ship(field, coords);
        coords[0]++;
        field = destroy_ship(field, coords);
        coords[0] = coords[0] + 2;
        field = destroy_ship(field, coords);
        return field;
      }
      if (field[coords[0] - 1][coords[1]] == "У" &&
          field[coords[0] + 1][coords[1]] == "У") {
        field = destroy_ship(field, coords);
        coords[0]--;
        field = destroy_ship(field, coords);
        coords[0]++;
        field = destroy_ship(field, coords);
        return field;
      }

      if (field[coords[0]][coords[1] - 1] == "У" &&
          field[coords[0]][coords[1] - 2] == "У") {
        field = destroy_ship(field, coords);
        coords[1]--;
        field = destroy_ship(field, coords);
        coords[1] = coords[1] - 2;
        field = destroy_ship(field, coords);
        return field;
      }
      if (field[coords[0]][coords[1] + 1] == "У" &&
          field[coords[0]][coords[1] + 2] == "У") {
        field = destroy_ship(field, coords);
        coords[1]++;
        field = destroy_ship(field, coords);
        coords[1] = coords[1] + 2;
        field = destroy_ship(field, coords);
        return field;
      }
      if (field[coords[0]][coords[1] - 1] == "У" &&
          field[coords[0]][coords[1] + 1] == "У") {
        field = destroy_ship(field, coords);
        coords[1]--;
        field = destroy_ship(field, coords);
        coords[1]++;
        field = destroy_ship(field, coords);
        return field;
      }
    }

    if (field[coords[0]][coords[1]] == "Л") {
      if (field[coords[0]][coords[1] - 1] == "У" &&
          field[coords[0]][coords[1] - 2] == "У" &&
          field[coords[0]][coords[1] - 3] == "У") {
        field = destroy_ship(field, coords);
        coords[1]--;
        field = destroy_ship(field, coords);
        coords[1] = coords[1] - 2;
        field = destroy_ship(field, coords);
        coords[1] = coords[1] - 3;
        field = destroy_ship(field, coords);
        return field;
      }

      if (field[coords[0]][coords[1] - 1] == "У" &&
          field[coords[0]][coords[1] - 2] == "У" &&
          field[coords[0]][coords[1] + 1] == "У") {
        field = destroy_ship(field, coords);
        coords[1]--;
        field = destroy_ship(field, coords);
        coords[1] = coords[1] - 2;
        field = destroy_ship(field, coords);
        coords[1] = coords[1] + 1;
        field = destroy_ship(field, coords);
        return field;
      }

      if (field[coords[0]][coords[1] - 1] == "У" &&
          field[coords[0]][coords[1] + 2] == "У" &&
          field[coords[0]][coords[1] + 1] == "У") {
        field = destroy_ship(field, coords);
        coords[1]--;
        field = destroy_ship(field, coords);
        coords[1] = coords[1] + 2;
        field = destroy_ship(field, coords);
        coords[1] = coords[1] + 1;
        field = destroy_ship(field, coords);
        return field;
      }

      if (field[coords[0]][coords[1] + 3] == "У" &&
          field[coords[0]][coords[1] + 2] == "У" &&
          field[coords[0]][coords[1] + 1] == "У") {
        field = destroy_ship(field, coords);
        coords[1] = coords[1] + 2;
        field = destroy_ship(field, coords);
        coords[1] = coords[1] + 2;
        field = destroy_ship(field, coords);
        coords[1] = coords[1] + 1;
        field = destroy_ship(field, coords);
        return field;
      }

      if (field[coords[0] - 1][coords[1]] == "У" &&
          field[coords[0] - 2][coords[1]] == "У" &&
          field[coords[0] - 3][coords[1]] == "У") {
        field = destroy_ship(field, coords);
        coords[0]--;
        field = destroy_ship(field, coords);
        coords[0] = coords[0] - 2;
        field = destroy_ship(field, coords);
        coords[0] = coords[0] - 3;
        field = destroy_ship(field, coords);
        return field;
      }

      if (field[coords[0] - 1][coords[1]] == "У" &&
          field[coords[0] - 2][coords[1]] == "У" &&
          field[coords[0] + 1][coords[1]] == "У") {
        field = destroy_ship(field, coords);
        coords[0]--;
        field = destroy_ship(field, coords);
        coords[0] = coords[0] - 2;
        field = destroy_ship(field, coords);
        coords[0] = coords[0] + 1;
        field = destroy_ship(field, coords);
        return field;
      }

      if (field[coords[0] - 1][coords[1]] == "У" &&
          field[coords[0] + 2][coords[1]] == "У" &&
          field[coords[0] + 1][coords[1]] == "У") {
        field = destroy_ship(field, coords);
        coords[0]--;
        field = destroy_ship(field, coords);
        coords[0] = coords[0] + 2;
        field = destroy_ship(field, coords);
        coords[0] = coords[0] + 1;
        field = destroy_ship(field, coords);
        return field;
      }

      if (field[coords[0] + 3][coords[1]] == "У" &&
          field[coords[0] + 2][coords[1]] == "У" &&
          field[coords[0] + 1][coords[1]] == "У") {
        field = destroy_ship(field, coords);
        coords[0] = coords[0] + 2;
        field = destroy_ship(field, coords);
        coords[0] = coords[0] + 2;
        field = destroy_ship(field, coords);
        coords[0] = coords[0] + 1;
        field = destroy_ship(field, coords);
        return field;
      }
    }
  }
  return field;
}

List<List<String>> destroy_ship(List<List<String>> field, List<int> coords) {
  for (int i = 1; i >= -1; i--) {
    for (int j = 1; j >= -1; j--) {
      if (field[coords[0] - i][coords[1] - j] == "~") {
        field[coords[0] - i][coords[1] - j] == "-";
      }
    }
  }
  return field;
}

bool check_no_fleet(List<List<String>> field) {
  bool x = true;
  field.forEach((row) {
    row.forEach((coords) {
      if (coords == "Ш" || coords == "Э" || coords == "К" || coords == "Л") {
        x = false;
      }
    });
  });
  return x;
}

List<List<String>> place_fleet() {
  TypeOfship battleship = TypeOfship(); //Л (линкор 4 клетки)
  TypeOfship cruiser = TypeOfship(); //К (крейсер 3 клетки)
  TypeOfship destroyer = TypeOfship(); //Э (эсминец 2 клетки)
  TypeOfship boat = TypeOfship(); //Ш (шлюпка 1 клетка)
  List<List<String>> matrixF = emptyfield;
  battleship.amountlife = 4;
  battleship.Type = "Л";
  cruiser.amountlife = 3;
  cruiser.Type = "К";
  destroyer.amountlife = 2;
  destroyer.Type = "Э";
  boat.amountlife = 1;
  boat.Type = "Ш";
  int amount = 10;
  int amountB = 1; //Л (линкор 4 клетки)
  int amountC = 2; //К (крейсер 3 клетки)
  int amountD = 3; //Э (эсминец 2 клетки)
  int amountS = 4; //Ш (шлюпка 1 клетка)
  while (!(amount == 0)) {
    matrixF.forEach((row) {
      row.forEach((action) {
        if (action == "~") {
          stdout.write('\x1B[34m$action\x1B[0m');
        } else if (action == "Ш" ||
            action == "Э" ||
            action == "К" ||
            action == "Л") {
          stdout.write('\x1B[32m$action\x1B[0m');
        } else {
          stdout.write('\x1B[33m$action\x1B[0m');
        }
      });
      print("");
    });

    stdout.write("Какой корабль хотите расположить? ");
    if (!(amountB == 0)) {
      stdout.write("Л 4 клетки(осталость: ");
      stdout.write(amountB);
      stdout.write(") ");
    }
    if (!(amountC == 0)) {
      stdout.write("Э 3 клетки(осталость: ");
      stdout.write(amountC);
      stdout.write(") ");
    }
    if (!(amountD == 0)) {
      stdout.write("К 2 клетки(осталость: ");
      stdout.write(amountD);
      stdout.write(") ");
    }
    if (!(amountS == 0)) {
      stdout.write("Ш 1 клетка(осталость: ");
      stdout.write(amountS);
      stdout.write(") ");
    }
    print("");

    String? answer = stdin.readLineSync(encoding: utf8);
    print("Принято`");
    if (answer == "1" && amountB != 0) {
      print("Принято");
      List<List<int>> matrix = place_ship(battleship.amountlife, matrixF);
      matrix.forEach((action) {
        matrixF[action[0]][action[1]] = "Л";
      });
      amount--;
      amountB--;
    }
    if (answer == "Э" && amountC != 0) {
      print("Принято");
      List<List<int>> matrix = place_ship(battleship.amountlife, matrixF);
      matrix.forEach((action) {
        matrixF[action[0]][action[1]] = "Э";
      });
      amount--;
      amountC--;
    }
    if (answer == "К" && amountD != 0) {
      print("Принято");
      List<List<int>> matrix = place_ship(battleship.amountlife, matrixF);
      matrix.forEach((action) {
        matrixF[action[0]][action[1]] = "К";
      });
      amount--;
      amountD--;
    }
    if (answer == "Ш" && amountS != 0) {
      print("Принято");
      List<List<int>> matrix = place_ship(battleship.amountlife, matrixF);
      matrix.forEach((action) {
        matrixF[action[0]][action[1]] = "Ш";
      });
      amount--;
      amountS--;
    }
  }

  return matrixF;
}

List<List<int>> place_ship(int size, List<List<String>> matrixF) {
  List<List<int>> coords = [];
  List<int> coords1 = [];
  while (true) {
    print(
      "Введите координаты крайней точки корабля в формате номер столбеца потом номер строки без пробелов",
    );
    String? a = stdin.readLineSync(encoding: utf8);
    if (a != null) {
      if (int.tryParse(a) != null) {
        List<String> singleWord = (a!.trim().split(""));

        singleWord.forEach((x) {
          int y = int.parse(x);
          if (y == 0) {
            y = 10;
          }
          coords1.add(y);
        });
      }

      if (place_check(matrixF, coords1)) {
        if (size == 1) {
          if (!place_check(matrixF, coords1)) {
            coords.add(coords1);
            return coords;
          }
        } else {
          print("Ввыберите координаты второй крайней точки корабля номером");
          if (coords1[1] - size >= 0) {
            List<int> coords2 = [coords1[0], coords1[1] - size];
            stdout.write("1) ");
            print(coords2);
          }
          if (coords1[1] + size >= 0) {
            List<int> coords2 = [coords1[0], coords1[1] + size];
            stdout.write("2) ");
            print(coords2);
          }

          if (coords1[0] - size >= 0) {
            List<int> coords2 = [coords1[0] - size, coords1[1]];
            stdout.write("3) ");
            print(coords2);
          }
          if (coords1[0] + size >= 0) {
            List<int> coords2 = [coords1[0] + size, coords1[1]];
            stdout.write("4) ");
            print(coords2);
          }
          while (true) {
            String? a = stdin.readLineSync(encoding: utf8);
            if (a == "1") {
              for (int i = size; i >= 0; i--) {
                coords.add([coords1[0], coords1[1] - i]);
              }
              break;
            }
            if (a == "2") {
              for (int i = size; i >= 0; i--) {
                coords.add([coords1[0], coords1[1] + i]);
              }
              break;
            }
            if (a == "3") {
              for (int i = size; i >= 0; i--) {
                coords.add([coords1[0] - i, coords1[1]]);
              }
              break;
            }
            if (a == "4") {
              for (int i = size; i >= 0; i--) {
                coords.add([coords1[0] + i, coords1[1]]);
              }
              break;
            }
          }
          int x = 0;
          coords.forEach((action) {
            if (!place_check(matrixF, action)) {
              x++;
            }
          });
          if (x == 0) {
            return coords;
          }
        }
      }
    }
  }
}

bool place_check(List<List<String>> matrix, List<int> coords) {
  if (matrix[coords[-1]][coords[-1]] == "~" &&
      matrix[coords[-1]][coords[0]] == "~" &&
      matrix[coords[-1]][coords[1]] == "~" &&
      matrix[coords[0]][coords[-1]] == "~" &&
      matrix[coords[0]][coords[0]] == "~" &&
      matrix[coords[0]][coords[1]] == "~" &&
      matrix[coords[1]][coords[-1]] == "~" &&
      matrix[coords[1]][coords[0]] == "~" &&
      matrix[coords[1]][coords[1]] == "~") {
    return true;
  } else {
    return false;
  }
}
