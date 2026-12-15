Safe change basic explanation:
- Create new working tree
- Create new feature branch
- If there are any uncommited changes, then they should be commited with a meaningful message
< Launch code change loop />
- Go back to the original branch
- If there are any uncommited changes, then put them into stash and clean the working directory
- Merge feature branch into the original
- If there we uncommited changes, then apply that stash
- If there are merge conflicts, then fix them with the priority of OURS (the original)
- If there was a merge conflicts, then create merge commit with a meaningful message

In the result, user should receive:
- command to review only changes from launch code change loop
- command to review merge conflict fix changes
- command to review all changes
- Command to view those changes that were applied after creation of feature branch, but before merge
- command to delete all agent's changes and return the original to the state before the merge. There should be no leftovers of past changes
- command to return the original branch to the state before the merge, however those agent's changes should not be deleted, but added to new working tree + new feature branch. User should immedietely receive the location where those changes are going to be placed
