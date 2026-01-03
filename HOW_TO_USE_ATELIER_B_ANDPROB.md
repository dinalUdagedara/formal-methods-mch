# Guide: Using Atelier B and ProB for Battleships Specification

## Overview
- **Atelier B**: Type checking and syntax validation
- **ProB**: Animation, simulation, and testing

---

## Part 1: Atelier B (Syntax Checking)

### Step 1: Open Atelier B
1. Launch Atelier B application
2. Create a new project or open existing workspace

### Step 2: Load Your Machine File
1. **File → Open** (or drag `Battleships.mch` into Atelier B)
2. Select `Battleships.mch` file
3. The file should appear in the editor

### Step 3: Type Check
1. **Right-click on the machine file** in the project tree
2. Select **"Type Check"** or **"Syntax Check"**
3. Look for errors in the output panel

### Common Atelier B Commands:
- **Syntax Check**: Checks if the syntax is correct
- **Type Check**: Verifies types and invariants
- **Pretty Print**: Formats the code nicely

### What to Look For:
- ✅ **No errors** = Syntax is correct!
- ❌ **Errors** = Check the error messages and fix issues

### Expected Output:
If successful, you should see:
```
Type checking successful
No errors found
```

---

## Part 2: ProB (Simulation & Testing)

### Step 1: Open ProB
1. Launch ProB application
2. ProB typically has a GUI with menus and panels

### Step 2: Load Your Machine
1. **File → Open Machine** (or similar menu option)
2. Navigate to and select `Battleships.mch`
3. Click **"Open"** or **"Load"**

### Step 3: Animate the Machine
1. Click **"Animate"** button or menu option
2. ProB will initialize the machine
3. You should see the initial state displayed

### Step 4: Test Operations
ProB allows you to execute operations interactively:

#### Testing DeploySubMarine:
1. Select operation: **`DeploySubMarine`**
2. Enter parameters:
   - `player`: `player1`
   - `row`: `1`
   - `col`: `1`
3. Click **"Execute"** or **"Apply"**
4. Check the result (should be `success`)

#### Testing DeployDestroyer:
1. Select operation: **`DeployDestroyer`**
2. Enter parameters:
   - `player`: `player1`
   - `row`: `1`
   - `col`: `2`
   - `orientation`: `horizontal`
3. Execute and check result

#### Testing Shoot:
1. First complete setup (deploy all ships for both players)
2. Select operation: **`Shoot`**
3. Enter parameters:
   - `player`: `player1`
   - `row`: `1`
   - `col`: `1`
4. Execute and check result (hit/miss/sunk)

### Step 5: Test Enquiry Operations
You can also test the enquiry operations:
- **`LocationOfShips(player1)`** - See ship positions
- **`ShipsLeft(player1)`** - Count remaining ships
- **`ShotsTaken(player1)`** - Count shots
- **`GameState`** - Check current game state

### Step 6: Complete Test Scenario
Try a complete game sequence:

1. **Setup Phase:**
   - DeploySubMarine(player1, 1, 1)
   - DeployDestroyer(player1, 1, 2, horizontal)
   - DeployCruiser(player1, 1, 4, horizontal)
   - DeploySubMarine(player2, 5, 5)
   - DeployDestroyer(player2, 5, 6, horizontal)
   - DeployCruiser(player2, 5, 8, horizontal)

2. **Playing Phase (should start automatically):**
   - Shoot(player1, 5, 5) → should hit submarine
   - Shoot(player2, 1, 1) → should hit submarine
   - Continue until one player wins

---

## Common Issues & Solutions

### Issue 1: Syntax Errors in Atelier B
**Problem**: Atelier B reports syntax errors
**Solution**: 
- Check error messages carefully
- Common issues: typos, missing operators, incorrect types
- Fix errors and re-check

### Issue 2: ProB Won't Animate
**Problem**: ProB shows errors when loading
**Solution**:
- Make sure Atelier B type checking passed first
- Check that all invariants are satisfied in initial state
- Look for constraint errors

### Issue 3: Operations Don't Execute
**Problem**: Can't execute operations in ProB
**Solution**:
- Check preconditions are satisfied
- Verify parameters are in correct ranges
- Check game state (e.g., can't shoot during setup)

### Issue 4: Unexpected Results
**Problem**: Operations return wrong values
**Solution**:
- Review operation logic
- Check state variables after each operation
- Use enquiry operations to inspect state

---

## Quick Reference

### Atelier B Workflow:
```
Open File → Type Check → Fix Errors → Repeat until clean
```

### ProB Workflow:
```
Open Machine → Animate → Test Operations → Verify Results
```

### Testing Checklist:
- [ ] Atelier B type check passes
- [ ] ProB loads machine successfully
- [ ] Initial state is correct
- [ ] DeploySubMarine works
- [ ] DeployDestroyer works
- [ ] DeployCruiser works
- [ ] Shoot operation works
- [ ] Enquiry operations return correct values
- [ ] Game state transitions correctly
- [ ] Win condition works

---

## Tips

1. **Start Small**: Test one operation at a time
2. **Check State**: Use enquiry operations to verify state changes
3. **Read Errors**: Error messages usually point to the issue
4. **Save Often**: Save your .mch file after fixes
5. **Test Edge Cases**: Try boundary values (row=10, col=10, etc.)

---

## Need Help?

If you encounter specific errors:
1. Copy the exact error message
2. Note which operation failed
3. Check the state before the operation
4. Review the operation's preconditions

Good luck with your testing! 🚢⚓

