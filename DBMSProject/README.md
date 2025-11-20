# Employee Linear Hash Index  
*A C++ implementation of a disk-based Linear Hashing index with overflow chaining and variable-length record storage.*

## Overview
This project implements a fully functional **Linear Hash Index** to store and search employee records from a CSV file. It simulates realistic database internals including:
- Variable-length records  
- 4KB page layouts  
- Slotted pages  
- Overflow chaining  
- Dynamic expansion using linear hashing  

Records are loaded from `Employee.csv`, serialized into fixed-size pages, and written into `EmployeeIndex.dat`. Queries search the index by employee ID.

## Features
- Variable-length record storage (ID, name, bio, manager_id)
- Slotted page architecture (44KB pages)
- Overflow page chaining
- Dynamic linear hashing (bucket splitting)
- CSV ingestion to binary index file
- Command-line search interface

## File Structure
```
.
├── main.cpp
├── classes.h
├── Employee.csv
├── EmployeeIndex.dat
└── EmployeeHashIndex_README.md
```

## How It Works
1. Records parsed from CSV.
2. Hashing maps employee ID to a bucket (page).
3. Insertion populates page or overflows if needed.
4. Slot directories manage variable-length records.
5. Searching follows overflow chains until found or exhausted.
6. Growth via linear hashing when load factor exceeds threshold.

## Running
Compile:
```
g++ -std=c++17 main.cpp -o hashindex
```

Build index and query:
```
./hashindex 10 27 53
```

## Output Example
```
Searching for Employee with ID: 27
    ID: 27
    NAME: Alice Smith
    BIO: Software Engineer
    MANAGER_ID: 10
```

## Concepts Demonstrated
- Linear hashing
- Slotted pages
- Overflow chaining
- Binary serialization
- On-disk database indexing

## Future Improvements
- Delete records
- Update support
- Add page caching
- Visual page structure visualization

## License
Educational and portfolio use only.
