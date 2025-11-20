
#include <string>
#include <iostream>
#include <stdexcept>
#include "classes.h"

using namespace std;


int main(int argc, char* const argv[]) {
    if (argc < 2) {
        cerr << "Usage: " << argv[0] << " <id1> <id2> ..." << endl;
        return 1;
    }

    LinearHashIndex hashIndex("EmployeeIndex.dat");
    hashIndex.createFromFile("Employee.csv");

    for (int i = 1; i < argc; ++i) {
        int id = stoi(argv[i]);
        cout << "Searching for Employee with ID: " << id << endl;
        hashIndex.findAndPrintEmployee(id);
    }

    return 0;
}


