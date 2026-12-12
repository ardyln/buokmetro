while true do
    rs.setOutput("left", true)
    os.sleep(1)
    rs.setOutput("left", false)
    os.sleep(10)
end
