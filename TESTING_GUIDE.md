# Testing Guide for Battleships Specification in ProB


## Prerequisites
- ✅ Atelier B type checking passed
- ✅ ProB has loaded the machine successfully
- ✅ Machine is in "Animate" mode

---

## Step 1: Initial State Check

When you first animate, verify:
- `gameState = setting_up` ✓
- All ships are empty: `player1_ships = {submarine |-> {}, destroyer |-> {}, cruiser |-> {}}`
- All hits/shots are 0
- Only deployment operations should be enabled

---

## Step 2: Test Deployment Phase

### 2.1 Deploy Submarine for Player 1

1. **Find operation**: `DeploySubMarine` in the "Enabled operations" panel
2. **Click on it** to see parameters
3. **Set parameters**:
   - `player`: `player1`
   - `position`: Click to enter, choose a coordinate like `(1|->1)` or `(5|->5)`
4. **Click "Execute"** or press Enter
5. **Expected result**: `--> success`
6. **Check state**: 
   - `player1_deployed` should now contain `{submarine}`
   - `player1_ships(submarine)` should contain your position

### 2.2 Deploy Submarine for Player 2

1. Execute `DeploySubMarine(player2, (6|->6))` (or any valid position)
2. **Expected result**: `--> success`

### 2.3 Deploy Destroyer for Player 1

1. **Find operation**: `DeployDestroyer`
2. **Set parameters**:
   - `player`: `player1`
   - `position`: `(1|->2)` (or any valid position)
   - `orientation`: `horizontal` (or `vertical`)
3. **Click "Execute"**
4. **Expected result**: `--> success`
5. **Check state**: 
   - `player1_deployed` should contain `{submarine, destroyer}`
   - `player1_ships(destroyer)` should contain 2 squares (e.g., `{(1|->2), (2|->2)}` for horizontal)

### 2.4 Test Error Cases (Optional but Recommended)

**Test deployment order enforcement:**
- Try `DeployDestroyer(player1, ...)` BEFORE deploying submarine
- **Expected**: `--> error_submarine_not_placed` ✓

**Test overlap detection:**
- Try deploying a ship on top of an existing ship
- **Expected**: `--> error_ship_overlap` ✓

**Test out of bounds:**
- Try deploying destroyer/cruiser at position (10|->10) with horizontal orientation
- **Expected**: `--> error_out_of_bounds` ✓

### 2.5 Deploy Cruiser for Player 1

1. Execute `DeployCruiser(player1, (1|->4), horizontal)`
2. **Expected result**: `--> success`
3. **Check state**: All 3 ships should be deployed for player1

### 2.6 Complete Player 2 Deployment

1. Execute `DeployDestroyer(player2, (6|->7), horizontal)`
2. Execute `DeployCruiser(player2, (6|->9), horizontal)`
3. **Check state**: After both players deploy cruiser, `gameState` should change to `playing` automatically!

---

## Step 3: Test Shooting Phase

### 3.1 Shoot at Player 2's Ships

1. **Find operation**: `Shoot` in enabled operations
2. **Set parameters**:
   - `player`: `player1`
   - `target`: Choose a position, e.g., `(6|->6)` (where player2's submarine is)
3. **Click "Execute"**
4. **Expected results**:
   - If you hit: `--> hit` or `--> sunk`
   - If you miss: `--> miss`
5. **Check state**:
   - `player1_shots` should increment
   - `player1_hits` should contain the target if it was a hit

### 3.2 Continue Shooting

1. Keep shooting at player2's ships
2. Try different positions
3. Watch for `--> sunk` when you complete a ship
4. When all of player2's ships are sunk, `gameState` should change to `player1_wins`

### 3.3 Test Error Cases for Shooting

**Test shooting during setup:**
- (You can't test this now, but the code prevents it)

**Test out of bounds:**
- Try `Shoot(player1, (11|->11))`
- **Expected**: `--> error_out_of_bounds` ✓

---

## Step 4: Test Enquiry Operations

These operations don't change state, just return information:

### 4.1 LocationOfShips

1. **Find operation**: `LocationOfShips`
2. **Set parameter**: `player1` (or `player2`)
3. **Click "Execute"**
4. **Expected**: Returns set of all squares containing ships for that player
5. **Verify**: Should match the union of all deployed ships

### 4.2 ShipsLeft

1. **Find operation**: `ShipsLeft`
2. **Set parameter**: `player1` (or `player2`)
3. **Click "Execute"**
4. **Expected**: Returns number of ships not yet fully sunk
5. **Test**: 
   - Before any hits: Should return 3 (all ships)
   - After some hits: Should return number of ships with at least one square not hit
   - After all ships sunk: Should return 0

### 4.3 ShotsTaken

1. **Find operation**: `ShotsTaken`
2. **Set parameter**: `player1` (or `player2`)
3. **Click "Execute"**
4. **Expected**: Returns number of shots that player has taken
5. **Verify**: Should match the `player1_shots` or `player2_shots` variable

### 4.4 GameState

1. **Find operation**: `GameState`
2. **Click "Execute"** (no parameters)
3. **Expected**: Returns current game state
4. **Verify**: 
   - During setup: `--> setting_up`
   - During play: `--> playing`
   - After win: `--> player1_wins` or `--> player2_wins`

---

## Step 5: Complete Game Test Scenario

Here's a complete test sequence:

### Setup Phase:
```
1. DeploySubMarine(player1, (1|->1))          --> success
2. DeploySubMarine(player2, (6|->6))          --> success
3. DeployDestroyer(player1, (1|->2), horizontal)  --> success
4. DeployDestroyer(player2, (6|->7), horizontal)  --> success
5. DeployCruiser(player1, (1|->4), horizontal)    --> success
6. DeployCruiser(player2, (6|->9), horizontal)    --> success
   [gameState should now be "playing"]
```

### Playing Phase:
```
7. Shoot(player1, (6|->6))    --> hit (submarine hit)
8. Shoot(player1, (6|->7))    --> hit (destroyer hit)
9. Shoot(player1, (6|->8))    --> hit or sunk (destroyer completed)
10. Shoot(player1, (6|->9))   --> hit (cruiser hit)
11. Shoot(player1, (6|->10))  --> hit (cruiser hit)
12. Shoot(player1, (6|->11))  --> sunk (cruiser completed)
    [gameState should now be "player1_wins"]
```

---

## Step 6: Verify State Properties

Throughout testing, check the "State Properties" panel to verify:

- ✅ Ships are stored correctly
- ✅ Hits are recorded correctly
- ✅ Shot counts increment
- ✅ Game state transitions correctly
- ✅ Invariants remain satisfied (no errors shown)

---

## Common Issues & Solutions

### Issue: Operation not enabled
- **Cause**: Preconditions not met
- **Solution**: Check game state, deployment order, etc.

### Issue: Unexpected error
- **Cause**: Invalid parameters or state
- **Solution**: Check the error message and verify your parameters

### Issue: Operation doesn't execute
- **Cause**: Precondition violation
- **Solution**: Check that all preconditions are satisfied (look at PRE clause)

---

## Quick Test Checklist

- [ ] DeploySubMarine works for both players
- [ ] DeployDestroyer works (horizontal and vertical)
- [ ] DeployCruiser works (horizontal and vertical)
- [ ] Deployment order is enforced (can't deploy destroyer before submarine)
- [ ] Ship overlap is detected
- [ ] Out of bounds is detected
- [ ] Game state changes to "playing" after both players deploy cruiser
- [ ] Shoot operation works (hit/miss/sunk)
- [ ] Game state changes to "player1_wins" or "player2_wins" when all ships sunk
- [ ] LocationOfShips returns correct positions
- [ ] ShipsLeft returns correct count
- [ ] ShotsTaken returns correct count
- [ ] GameState returns current state

---

**Happy Testing!** 🎮🚢

