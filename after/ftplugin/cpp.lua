-- C++: compile & run the current file (single-file exercises)
vim.keymap.set("n", "<leader>cx", function()
  vim.cmd("write")
  local src = vim.fn.shellescape(vim.fn.expand("%:p"))
  local out = vim.fn.shellescape(vim.fn.expand("%:p:r"))
  vim.cmd(
    "botright split | resize 15 | terminal g++ -std=c++23 -Wall -Wextra -Wpedantic -g -fsanitize=address,undefined "
      .. src .. " -o " .. out .. " && " .. out
  )
  vim.cmd("startinsert")
end, { buffer = true, desc = "Compile & Run (g++)" })
