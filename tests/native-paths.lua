-- Print the native parser worker and runtime for the native cases, one per line.
-- CUBRID_TEST_WORKER and CUBRID_TEST_RUNTIME override each value. Otherwise the worker
-- comes from the plugin's own discovery for CUBRID_TEST_SERVER, and the runtime from
-- the runtimePrefix in the manifest beside the worker.
local function fail(message)
  io.stderr:write(message, '\n')
  os.exit(1)
end
local worker = vim.env.CUBRID_TEST_WORKER
if not worker or worker == '' then
  local server = vim.env.CUBRID_TEST_SERVER or fail('CUBRID_TEST_SERVER is not set')
  local resolved = require('cubrid.environment').resolve({ server = server, settings = {} })
  if resolved.error then
    fail('Cannot discover the native parser worker: ' .. resolved.error
      .. ' Set CUBRID_TEST_WORKER and CUBRID_TEST_RUNTIME to absolute paths.')
  end
  worker = resolved.native.parserWorker
end
local runtime = vim.env.CUBRID_TEST_RUNTIME
if not runtime or runtime == '' then
  local manifest = vim.fn.fnamemodify(worker, ':h') .. '/manifest.json'
  local ok, info = pcall(function() return vim.json.decode(table.concat(vim.fn.readfile(manifest), '\n')) end)
  runtime = ok and type(info) == 'table' and info.runtimePrefix or nil
  if type(runtime) ~= 'string' then fail('Cannot read runtimePrefix from ' .. manifest .. '. Set CUBRID_TEST_RUNTIME.') end
end
for name, path in pairs({ CUBRID_TEST_WORKER = worker, CUBRID_TEST_RUNTIME = runtime }) do
  if path:sub(1, 1) ~= '/' or path:find('\n') then fail(name .. ' must be an absolute single-line path: ' .. path) end
end
io.stdout:write(worker, '\n', runtime, '\n')
