local ok, ts_comments = pcall(require, "ts-comments")
if not ok then
  return
end

ts_comments.setup({})
