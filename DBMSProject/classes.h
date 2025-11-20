#include <fstream>
#include <iostream>
#include <sstream>
#include <vector>
#include <unordered_map>
#include <cstring>
#include <cmath>

using namespace std;

class Record {
public:
    int id, manager_id; // Employee ID and their manager's ID
    string bio, name; // Employee name and biography

    Record(vector<string> &fields) {
        id = stoi(fields[0]);
        name = fields[1];
        bio = fields[2];
        manager_id = stoi(fields[3]);
    }

    int get_size() const {
        return sizeof(id) + sizeof(manager_id) + sizeof(int) + name.size() + sizeof(int) + bio.size(); 
    }

    string serialize() const {
        ostringstream oss;
        oss.write(reinterpret_cast<const char *>(&id), sizeof(id));
        oss.write(reinterpret_cast<const char *>(&manager_id), sizeof(manager_id));
        int name_len = name.size();
        int bio_len = bio.size();
        oss.write(reinterpret_cast<const char *>(&name_len), sizeof(name_len));
        oss.write(name.c_str(), name.size());
        oss.write(reinterpret_cast<const char *>(&bio_len), sizeof(bio_len));
        oss.write(bio.c_str(), bio.size());
        return oss.str();
    }

    void print() const {
        cout << "\tID: " << id << "\n";
        cout << "\tNAME: " << name << "\n";
        cout << "\tBIO: " << bio << "\n";
        cout << "\tMANAGER_ID: " << manager_id << "\n";
    }
};

class Page {
public:
    vector<Record> records;
    vector<pair<int, int>> slot_directory;
    int cur_size = sizeof(int);
    int overflowPointerIndex;

    Page() : overflowPointerIndex(-1) {}

    bool insert_record_into_page(const Record &r) {
        int record_size = r.get_size();
        int slot_size = sizeof(int) * 2;
        if (cur_size + record_size + slot_size > 4096) {
            return false;
        } else {
            records.push_back(r);
            int offset = cur_size;
            slot_directory.emplace_back(offset, record_size);
            cur_size += record_size + slot_size;
            return true;
        }
    }

    void write_into_data_file(ostream &out) const {
        char page_data[4096] = {0};
        int offset = 0;

        for (const auto &record: records) {
            string serialized = record.serialize();
            memcpy(page_data + offset, serialized.c_str(), serialized.size());
            offset += serialized.size();
        }

        int slot_offset = 4096 - sizeof(int);
        memcpy(page_data + slot_offset, &overflowPointerIndex, sizeof(int));

        for (auto it = slot_directory.rbegin(); it != slot_directory.rend(); ++it) {
            slot_offset -= sizeof(int) * 2;
            memcpy(page_data + slot_offset, &it->first, sizeof(int));
            memcpy(page_data + slot_offset + sizeof(int), &it->second, sizeof(int));
        }

        out.write(page_data, sizeof(page_data));
    }

    bool read_from_data_file(istream &in) {
        char page_data[4096] = {0};
        in.read(page_data, 4096);

        if (in.gcount() == 4096) {
            memcpy(&overflowPointerIndex, page_data + 4096 - sizeof(int), sizeof(int));
            return true;
        }

        if (in.gcount() > 0) {
            cerr << "Incomplete read: Expected 4096 bytes, but only read " << in.gcount() << " bytes." << endl;
        }

        return false;
    }
};

class LinearHashIndex {
private:
    const int Page_SIZE = 4096;
    int n;
    int i;
    int numRecords;
    string fileName;

    int compute_hash_value(int id) {
        return id % static_cast<int>(pow(2, 12));
    }

    void addRecordToIndex(int pageIndex, const Record &record) {
        fstream indexFile(fileName, ios::binary | ios::in | ios::out);
        if (!indexFile) {
            cerr << "Error: Unable to open index file for adding record." << endl;
            return;
        }

        Page page;
        indexFile.seekg(pageIndex * Page_SIZE, ios::beg);
        if (!page.read_from_data_file(indexFile)) {
            page = Page();
        }

        if (!page.insert_record_into_page(record)) {
            handleOverflow(indexFile, page, record);
        } else {
            indexFile.seekp(pageIndex * Page_SIZE, ios::beg);
            page.write_into_data_file(indexFile);
        }

        numRecords++;
        OverflowHandler();
        indexFile.close();
    }

    void handleOverflow(fstream &indexFile, Page &currentPage, const Record &record) {
        int overflowPageIndex = currentPage.overflowPointerIndex;

        while (true) {
            if (overflowPageIndex == -1) {
                overflowPageIndex = 5000 + numRecords;
                currentPage.overflowPointerIndex = overflowPageIndex;

                indexFile.seekp(overflowPageIndex * Page_SIZE, ios::beg);
                Page overflowPage;
                overflowPage.insert_record_into_page(record);
                overflowPage.write_into_data_file(indexFile);
                break;
            } else {
                indexFile.seekg(overflowPageIndex * Page_SIZE, ios::beg);
                Page overflowPage;
                overflowPage.read_from_data_file(indexFile);

                if (overflowPage.insert_record_into_page(record)) {
                    indexFile.seekp(overflowPageIndex * Page_SIZE, ios::beg);
                    overflowPage.write_into_data_file(indexFile);
                    break;
                } else {
                    overflowPageIndex = overflowPage.overflowPointerIndex;
                }
            }
        }
    }

    void OverflowHandler() {
        int averageRecordsPerPage = numRecords / n;
        int maxRecordsPerPage = (0.7 * (Page_SIZE - sizeof(int))) / sizeof(Record);

        if (averageRecordsPerPage > maxRecordsPerPage) {
            n++;
            if (n > pow(2, i)) {
                i++;
            }
            redistributeRecords();
        }
    }

    void redistributeRecords() {
        fstream indexFile(fileName, ios::binary | ios::in | ios::out);

        for (int pageIndex = 0; pageIndex < n; pageIndex++) {
            Page page;
            indexFile.seekg(pageIndex * Page_SIZE, ios::beg);
            page.read_from_data_file(indexFile);

            for (const auto &record : page.records) {
                int newHashValue = compute_hash_value(record.id);
                if (newHashValue != pageIndex) {
                    addRecordToIndex(newHashValue, record);
                }
            }
        }

        indexFile.close();
    }

    void searchRecordByIdInPage(int pageIndex, int id) {
        ifstream indexFile(fileName, ios::binary | ios::in);
        indexFile.seekg(pageIndex * Page_SIZE, ios::beg);

        Page page;
        page.read_from_data_file(indexFile);

        bool found = false;
        do {
            for (const auto &record : page.records) {
                if (record.id == id) {
                    record.print();
                    found = true;
                    break;
                }
            }
            if (found) break;

            if (page.overflowPointerIndex != -1) {
                indexFile.seekg(page.overflowPointerIndex * Page_SIZE, ios::beg);
                page.read_from_data_file(indexFile);
            } else {
                break;
            }
        } while (page.overflowPointerIndex != -1);

        if (!found) {
            cout << "Record with ID " << id << " not found." << endl;
        }

        indexFile.close();
    }

public:
    LinearHashIndex(string indexFileName) : numRecords(0), fileName(indexFileName) {  
        n = 4;
        i = 2;
    }

    void createFromFile(string csvFileName) {
        ifstream csvFile(csvFileName);
        string line;

        while (getline(csvFile, line)) {
            stringstream ss(line);
            string item;
            vector<string> fields;
            while (getline(ss, item, ',')) {
                fields.push_back(item);
            }
            Record record(fields);

            int hashValue = compute_hash_value(record.id);
            addRecordToIndex(hashValue, record);
        }

        csvFile.close();
    }

    void findAndPrintEmployee(int id) {
        int hashValue = compute_hash_value(id);
        searchRecordByIdInPage(hashValue, id);
    }
};