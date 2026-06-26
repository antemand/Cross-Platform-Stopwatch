# ---------------------------------------------------------------------------
# Stopwatch unit tests
# Qt6 is already found in the parent CMakeLists.txt.
# ---------------------------------------------------------------------------
qt_add_executable(StopwatchTests
    StopwatchTests.cpp
    ../src/models/stopwatchmodel.h
    ../src/models/stopwatchmodel.cpp
    ../src/controllers/stopwatchcontroller.h
    ../src/controllers/stopwatchcontroller.cpp
)

target_link_libraries(StopwatchTests PRIVATE
    Qt6::Core
    Qt6::Qml
    Qt6::Test
)

target_include_directories(StopwatchTests PRIVATE
    ${CMAKE_SOURCE_DIR}/src
)

add_test(NAME StopwatchTests COMMAND StopwatchTests)
