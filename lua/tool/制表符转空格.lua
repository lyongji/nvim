-- 制表符转空格：把整个文件的 Tab 替换为空格（协程分块处理，大文件不卡顿）
--- 将当前文件的制表符转为空格
local function tab_to_space()
  local sw = vim.fn.shiftwidth()
  local space = string.rep(" ", sw)
  -- 每次调用新建协程：处理完整文件后自然结束（dead），避免无限调度
  local tts = coroutine.create(function(sp)
    local lnr = vim.fn.line("$")
    for i = 1, lnr, 1 do
      local line = vim.fn.getline(i)
      line = string.gsub(line, "\t", sp)
      vim.fn.setline(i, line)
      -- 每 100 行让出一次，让事件循环处理其他任务，避免大文件阻塞 UI
      if i % 100 == 0 then
        coroutine.yield()
      end
    end
  end)

  local function step()
    local ok, err = coroutine.resume(tts, space)
    if not ok then
      vim.notify("制表符转空格失败: " .. tostring(err), vim.log.levels.ERROR)
      return
    end
    if coroutine.status(tts) ~= "dead" then
      vim.schedule(step) -- 分块继续，每块之间让出事件循环
    end
  end
  step()
end

return { tab_to_space = tab_to_space }
