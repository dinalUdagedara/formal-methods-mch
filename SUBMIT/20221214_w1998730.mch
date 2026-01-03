MACHINE Battleships

SETS
    PLAYER = {player1, player2};
    SHIP_TYPE = {submarine, destroyer, cruiser};
    ORIENTATION = {horizontal, vertical};
    GAME_STATE = {setting_up, playing, player1_wins, player2_wins};
    RESULT = {success, hit, miss, sunk, error_submarine_not_placed, error_destroyer_not_placed, 
              error_cruiser_already_placed, error_destroyer_already_placed, error_submarine_already_placed,
              error_ship_overlap, error_setup_not_complete, error_out_of_bounds, error_not_your_turn}

CONSTANTS
    GridSize,
    Grid,
    ShipSizes

PROPERTIES
    GridSize : NAT1 & GridSize = 10 &
    Grid = (1..GridSize) * (1..GridSize) &
    ShipSizes : SHIP_TYPE --> NAT1 & 
    ShipSizes = {submarine |-> 1, destroyer |-> 2, cruiser |-> 3}

VARIABLES
    player1_board,
    player2_board,
    player1_deployed,
    player2_deployed,
    player1_shots_count,
    player2_shots_count,
    currentPlayer,
    gameState

INVARIANT
    player1_board : Grid +-> SHIP_TYPE &
    player2_board : Grid +-> SHIP_TYPE &
    player1_deployed <: SHIP_TYPE &
    player2_deployed <: SHIP_TYPE &
    player1_shots_count : NAT &
    player2_shots_count : NAT &
    currentPlayer : PLAYER &
    gameState : GAME_STATE &
    
    /* Deployment order is respected */
    (destroyer : player1_deployed => submarine : player1_deployed) &
    (cruiser : player1_deployed => destroyer : player1_deployed) &
    (destroyer : player2_deployed => submarine : player2_deployed) &
    (cruiser : player2_deployed => destroyer : player2_deployed)

INITIALISATION
    player1_board := {} ||
    player2_board := {} ||
    player1_deployed := {} ||
    player2_deployed := {} ||
    player1_shots_count := 0 ||
    player2_shots_count := 0 ||
    currentPlayer := player1 ||
    gameState := setting_up

OPERATIONS

    report <-- DeploySubMarine(player, position) =
        PRE
            player : PLAYER &
            position : Grid &
            gameState = setting_up
        THEN
            IF player = player1 THEN
                IF submarine : player1_deployed THEN
                    report := error_submarine_already_placed
                ELSE
                    player1_board := player1_board \/ {position |-> submarine} ||
                    player1_deployed := player1_deployed \/ {submarine} ||
                    report := success ||
                    IF cruiser : player1_deployed & cruiser : player2_deployed THEN
                        gameState := playing
                    END
                END
            ELSE
                IF submarine : player2_deployed THEN
                    report := error_submarine_already_placed
                ELSE
                    player2_board := player2_board \/ {position |-> submarine} ||
                    player2_deployed := player2_deployed \/ {submarine} ||
                    report := success ||
                    IF cruiser : player1_deployed & cruiser : player2_deployed THEN
                        gameState := playing
                    END
                END
            END
        END;

    report <-- DeployDestroyer(player, position, orientation) =
        PRE
            player : PLAYER &
            position : Grid &
            orientation : ORIENTATION &
            gameState = setting_up
        THEN
            ANY col, row WHERE
                col : 1..GridSize & row : 1..GridSize &
                position = (col |-> row)
            THEN
                IF orientation = horizontal THEN
                    IF col + 1 > GridSize THEN
                        report := error_out_of_bounds
                    ELSE
                        LET pos2 BE pos2 = ((col + 1) |-> row) IN
                            IF player = player1 THEN
                                IF submarine /: player1_deployed THEN
                                    report := error_submarine_not_placed
                                ELSIF destroyer : player1_deployed THEN
                                    report := error_destroyer_already_placed
                                ELSIF position : dom(player1_board) or pos2 : dom(player1_board) THEN
                                    report := error_ship_overlap
                                ELSE
                                    player1_board := player1_board \/ {position |-> destroyer, pos2 |-> destroyer} ||
                                    player1_deployed := player1_deployed \/ {destroyer} ||
                                    report := success ||
                                    IF cruiser : player1_deployed & cruiser : player2_deployed THEN
                                        gameState := playing
                                    END
                                END
                            ELSE
                                IF submarine /: player2_deployed THEN
                                    report := error_submarine_not_placed
                                ELSIF destroyer : player2_deployed THEN
                                    report := error_destroyer_already_placed
                                ELSIF position : dom(player2_board) or pos2 : dom(player2_board) THEN
                                    report := error_ship_overlap
                                ELSE
                                    player2_board := player2_board \/ {position |-> destroyer, pos2 |-> destroyer} ||
                                    player2_deployed := player2_deployed \/ {destroyer} ||
                                    report := success ||
                                    IF cruiser : player1_deployed & cruiser : player2_deployed THEN
                                        gameState := playing
                                    END
                                END
                            END
                        END
                    END
                ELSE /* vertical */
                    IF row + 1 > GridSize THEN
                        report := error_out_of_bounds
                    ELSE
                        LET pos2 BE pos2 = (col |-> (row + 1)) IN
                            IF player = player1 THEN
                                IF submarine /: player1_deployed THEN
                                    report := error_submarine_not_placed
                                ELSIF destroyer : player1_deployed THEN
                                    report := error_destroyer_already_placed
                                ELSIF position : dom(player1_board) or pos2 : dom(player1_board) THEN
                                    report := error_ship_overlap
                                ELSE
                                    player1_board := player1_board \/ {position |-> destroyer, pos2 |-> destroyer} ||
                                    player1_deployed := player1_deployed \/ {destroyer} ||
                                    report := success ||
                                    IF cruiser : player1_deployed & cruiser : player2_deployed THEN
                                        gameState := playing
                                    END
                                END
                            ELSE
                                IF submarine /: player2_deployed THEN
                                    report := error_submarine_not_placed
                                ELSIF destroyer : player2_deployed THEN
                                    report := error_destroyer_already_placed
                                ELSIF position : dom(player2_board) or pos2 : dom(player2_board) THEN
                                    report := error_ship_overlap
                                ELSE
                                    player2_board := player2_board \/ {position |-> destroyer, pos2 |-> destroyer} ||
                                    player2_deployed := player2_deployed \/ {destroyer} ||
                                    report := success ||
                                    IF cruiser : player1_deployed & cruiser : player2_deployed THEN
                                        gameState := playing
                                    END
                                END
                            END
                        END
                    END
                END
            END
        END;

    report <-- DeployCruiser(player, position, orientation) =
        PRE
            player : PLAYER &
            position : Grid &
            orientation : ORIENTATION &
            gameState = setting_up
        THEN
            ANY col, row WHERE
                col : 1..GridSize & row : 1..GridSize &
                position = (col |-> row)
            THEN
                IF orientation = horizontal THEN
                    IF col + 2 > GridSize THEN
                        report := error_out_of_bounds
                    ELSE
                        LET pos2, pos3 BE pos2 = ((col + 1) |-> row) & pos3 = ((col + 2) |-> row) IN
                            IF player = player1 THEN
                                IF destroyer /: player1_deployed THEN
                                    report := error_destroyer_not_placed
                                ELSIF cruiser : player1_deployed THEN
                                    report := error_cruiser_already_placed
                                ELSIF position : dom(player1_board) or pos2 : dom(player1_board) or pos3 : dom(player1_board) THEN
                                    report := error_ship_overlap
                                ELSE
                                    player1_board := player1_board \/ {position |-> cruiser, pos2 |-> cruiser, pos3 |-> cruiser} ||
                                    player1_deployed := player1_deployed \/ {cruiser} ||
                                    report := success ||
                                    IF cruiser : player2_deployed THEN
                                        gameState := playing
                                    END
                                END
                            ELSE
                                IF destroyer /: player2_deployed THEN
                                    report := error_destroyer_not_placed
                                ELSIF cruiser : player2_deployed THEN
                                    report := error_cruiser_already_placed
                                ELSIF position : dom(player2_board) or pos2 : dom(player2_board) or pos3 : dom(player2_board) THEN
                                    report := error_ship_overlap
                                ELSE
                                    player2_board := player2_board \/ {position |-> cruiser, pos2 |-> cruiser, pos3 |-> cruiser} ||
                                    player2_deployed := player2_deployed \/ {cruiser} ||
                                    report := success ||
                                    IF cruiser : player1_deployed THEN
                                        gameState := playing
                                    END
                                END
                            END
                        END
                    END
                ELSE /* vertical */
                    IF row + 2 > GridSize THEN
                        report := error_out_of_bounds
                    ELSE
                        LET pos2, pos3 BE pos2 = (col |-> (row + 1)) & pos3 = (col |-> (row + 2)) IN
                            IF player = player1 THEN
                                IF destroyer /: player1_deployed THEN
                                    report := error_destroyer_not_placed
                                ELSIF cruiser : player1_deployed THEN
                                    report := error_cruiser_already_placed
                                ELSIF position : dom(player1_board) or pos2 : dom(player1_board) or pos3 : dom(player1_board) THEN
                                    report := error_ship_overlap
                                ELSE
                                    player1_board := player1_board \/ {position |-> cruiser, pos2 |-> cruiser, pos3 |-> cruiser} ||
                                    player1_deployed := player1_deployed \/ {cruiser} ||
                                    report := success ||
                                    IF cruiser : player2_deployed THEN
                                        gameState := playing
                                    END
                                END
                            ELSE
                                IF destroyer /: player2_deployed THEN
                                    report := error_destroyer_not_placed
                                ELSIF cruiser : player2_deployed THEN
                                    report := error_cruiser_already_placed
                                ELSIF position : dom(player2_board) or pos2 : dom(player2_board) or pos3 : dom(player2_board) THEN
                                    report := error_ship_overlap
                                ELSE
                                    player2_board := player2_board \/ {position |-> cruiser, pos2 |-> cruiser, pos3 |-> cruiser} ||
                                    player2_deployed := player2_deployed \/ {cruiser} ||
                                    report := success ||
                                    IF cruiser : player1_deployed THEN
                                        gameState := playing
                                    END
                                END
                            END
                        END
                    END
                END
            END
        END;

    report <-- Shoot(player, target) =
        PRE
            player : PLAYER &
            target : NAT * NAT &
            gameState = playing
        THEN
            IF player /= currentPlayer THEN
                report := error_not_your_turn
            ELSIF target /: Grid THEN
                report := error_out_of_bounds
            ELSIF player = player1 THEN
                player1_shots_count := player1_shots_count + 1 ||
                IF target : dom(player2_board) THEN
                    LET ship_type BE ship_type = player2_board(target) IN
                        LET new_board BE new_board = {target} <<| player2_board IN
                            player2_board := new_board ||
                            IF card(new_board~[{ship_type}]) = 0 THEN
                                player2_deployed := player2_deployed - {ship_type} ||
                                IF player2_deployed - {ship_type} = {} THEN
                                    gameState := player1_wins ||
                                    report := sunk
                                ELSE
                                    currentPlayer := player2 ||
                                    report := sunk
                                END
                            ELSE
                                currentPlayer := player2 ||
                                report := hit
                            END
                        END
                    END
                ELSE
                    currentPlayer := player2 ||
                    report := miss
                END
            ELSE
                player2_shots_count := player2_shots_count + 1 ||
                IF target : dom(player1_board) THEN
                    LET ship_type BE ship_type = player1_board(target) IN
                        LET new_board BE new_board = {target} <<| player1_board IN
                            player1_board := new_board ||
                            IF card(new_board~[{ship_type}]) = 0 THEN
                                player1_deployed := player1_deployed - {ship_type} ||
                                IF player1_deployed - {ship_type} = {} THEN
                                    gameState := player2_wins ||
                                    report := sunk
                                ELSE
                                    currentPlayer := player1 ||
                                    report := sunk
                                END
                            ELSE
                                currentPlayer := player1 ||
                                report := hit
                            END
                        END
                    END
                ELSE
                    currentPlayer := player1 ||
                    report := miss
                END
            END
        END;

    shipSquares <-- LocationOfShips(player) =
        PRE
            player : PLAYER
        THEN
            IF player = player1 THEN
                shipSquares := dom(player1_board)
            ELSE
                shipSquares := dom(player2_board)
            END
        END;

    shipsCount <-- ShipsLeft(player) =
        PRE
            player : PLAYER
        THEN
            IF player = player1 THEN
                shipsCount := card(player1_deployed)
            ELSE
                shipsCount := card(player2_deployed)
            END
        END;

    shotCount <-- ShotsTaken(player) =
        PRE
            player : PLAYER
        THEN
            IF player = player1 THEN
                shotCount := player1_shots_count
            ELSE
                shotCount := player2_shots_count
            END
        END;

    report <-- GameState =
        BEGIN
            report := gameState
        END

END