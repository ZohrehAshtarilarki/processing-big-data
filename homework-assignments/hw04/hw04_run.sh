#!bin/bash
# hw04_run.sh
# Usage: bash -x hw04_run.sh
# Example: bash -x /mnt/scratch/CS131_jelenag/students/zohreha/zohreh_ashtarilarki_HW_repo/hw04/hw04_run.sh


# Part A1 - Globbing
echo "Creating globbing files..."
touch notes.txt note1.txt noteA.md .bashrc fake.tsv

echo "Matching note?.txt:"
ls note?.txt

# Part A2 - Find by name/size/time
echo "Finding *.tsv files..."
find . -type f -name "*.tsv"

echo "Finding files ≥ 1 MB or 500k.."
find . -size +1M
find . -size +500k

echo "Finding files modified in the last 1 day..."
find . -mtime -1

echo "Counting *.tsv files..."
find . -type f -name "*.tsv" | wc -l

echo "Counting files ≥ 1 MB or 500k.."
find . -size +1M | wc -l
find . -size +500k | wc -l

echo "Counting files modified in the last 1 day..."
find . -mtime -1 | wc -l

# Part A3 - -exec vs xargs:
echo "Using the Amazon zip, create three dummy logs..."
mkdir logs

unzip -p /mnt/scratch/CS131_jelenag/amazon_reviews_multilingual_US_v1_00.tsv.zip | head -1000 > logs/a.log
unzip -p /mnt/scratch/CS131_jelenag/amazon_reviews_multilingual_US_v1_00.tsv.zip | head -1000 > logs/b.log
unzip -p /mnt/scratch/CS131_jelenag/amazon_reviews_multilingual_US_v1_00.tsv.zip | head -1000 > logs/c.log

echo "Use -exec to count lines across all logs..."
find logs -name "*.log" -exec wc -l {} \;

echo "Use -xargs to count lines across all logs..."
find logs -name "*.log" | xargs wc -l

# Part B - Regex Filters with grep:
echo "Creating 1K sample with header..."
(unzip -p /mnt/scratch/CS131_jelenag/amazon_reviews_multilingual_US_v1_00.tsv.zip| head -n1 && unzip -p /mnt/scratch/CS131_jelenag/amazon_reviews_multilingual_US_v1_00.tsv.zip | tail -n +2 | shuf -n 1000) > amazon_reviews_1k_random_hw4.tsv

echo "Count lines that contain "great(est)?"..."
grep -Eic 'great(est)?' amazon_reviews_1k_random_hw4.tsv

echo "Show lines that start with an uppercase letter in column 6 ..."
cut -f6 amazon_reviews_1k_random_hw4.tsv | grep -E '^[A-Z]' | head

echo "Count reviews whose title ends with a digit..."
cut -f6 amazon_reviews_1k_random_hw4.tsv | grep -Ec '[0-9]$'

echo "Filter out lines that do not mention return..."
tail -n +2 amazon_reviews_1k_random_hw4.tsv | grep -iv 'return' | head

# Part C - Pipelines (cut | sort | uniq -c | sort -nr | tee):
echo "Histogram with tee for most frequent star rating saved to out/hist_star_10k.txt (prints and saves)..."
tail -n +2 amazon_reviews_1k_random_hw4.tsv | cut -f8 | sort | uniq -c | sort -nr | tee out/hist_star_1k.txt

echo "Top 10 products by count using product_id, then attach titles..."
tail -n +2 amazon_reviews_1k_random_hw4.tsv | cut -d $'\t' -f5,6 | sort -t $'\t' -k1,1 -u > pid_title.tsv
join -t $'\t' -1 1 -2 1 <(tail -n +2 amazon_reviews_1k_random_hw4.tsv | cut -d $'\t' -f5 | sort | uniq -c | sort -nr | tr -s ' ' | cut -d' ' -f3,2 | tr ' ' '\t' |  sort -t $'\t' -k1,1) pid_title.tsv | sort -t $'\t' -k2,2nr | head -n 10

echo "Are product IDs in the first 1k vs last 1k mostly overlapping..."
tail -n +2 amazon_reviews_1k_random_hw4.tsv | head -n 500 | cut -f4 | sort -u > pid_first.txt
tail -n +2 amazon_reviews_1k_random_hw4.tsv | tail -n 500 | cut -f4 | sort -u > pid_second.txt
echo "Unique IDs in first half..."
comm -23 pid_first.txt pid_second.txt | wc -l
echo "Unique IDs in second half..."
comm -13 pid_first.txt pid_second.txt | wc -l
echo "Intersection..."
comm -12 pid_first.txt pid_second.txt | wc -l

# Part D - IDs → files (CUSTOMERS/ and PRODUCTS/):
mkdir -p ids/CUSTOMERS ids/PRODUCTS
echo "Pick 3 distinct customer IDs.."
tail -n +2 amazon_reviews_1k_random_hw4.tsv | cut -f2 | sort | uniq -c | sort -nr | head -n 3 | tr -s ' ' | cut -d' ' -f3 > out/top3_customers.txt

echo "Pick 3 distinct product IDs..."
tail -n +2 amazon_reviews_1k_random_hw4.tsv | cut -f4 | sort | uniq -c | sort -nr | head -n 3 | tr -s ' ' | cut -d' ' -f3 > out/ top3_products.txt

echo "For each customer ID, write its star ratings (one per line)..."
echo "Customer 1"
CID1=$(head -n 1 out/top3_customers.txt)
tail -n +2 amazon_reviews_1k_random_hw4.tsv | grep -F $'\t'"$CID1"$'\t' | cut -f8 > "ids/CUSTOMERS/${CID1}.txt"

echo "Customer 2"
CID2=$(head -n 2 out/top3_customers.txt | tail -n 1)
tail -n +2 amazon_reviews_1k_random_hw4.tsv | grep -F $'\t'"$CID2"$'\t' | cut -f8 > "ids/CUSTOMERS/${CID2}.txt"

echo "Customer 3"
CID3=$(head -n 3 out/top3_customers.txt | tail -n 1)
tail -n +2 amazon_reviews_1k_random_hw4.tsv | grep -F $'\t'"$CID3"$'\t' | cut -f8 > "ids/CUSTOMERS/${CID3}.txt"

echo "For each product ID, write its star ratings (one per line)..."
echo "Product 1"
PID1=$(head -n 1 out/top3_products.txt)
tail -n +2 amazon_reviews_1k_random_hw4.tsv | grep -F $'\t'"$PID1"$'\t' | cut -f8 > "ids/PRODUCTS/${PID1}.txt"

echo "Product 2"
PID2=$(head -n 2 out/top3_products.txt | tail -n 1)
tail -n +2 amazon_reviews_1k_random_hw4.tsv | grep -F $'\t'"$PID2"$'\t' | cut -f8 > "ids/PRODUCTS/${PID2}.txt"

echo "Product 3"
PID3=$(head -n 3 out/top3_products.txt | tail -n 1)
tail -n +2 amazon_reviews_1k_random_hw4.tsv | grep -F $'\t'"$PID2"$'\t' | cut -f8 > "ids/PRODUCTS/${PID3}.txt"

echo "rating distribution per file..."
sort -n "ids/CUSTOMERS/${CID1}.txt" | uniq -c
sort -n "ids/PRODUCTS/${PID1}.txt" | uniq -c

# Part E - Permissions demo (no sudo)
echo "Create share/ and set mode 770"
ls -ld share

echo "Create two files and a subdirectory"
touch share/file1.txt
touch share/file2.txt
mkdir share/subdir
echo "Show permissions before"
ls -l share
echo "Apply recursive permissions"
chmod -R 770 share
echo "Show permissions after"
ls -l share
echo "Create hard link and symbolic link"
cd share
ln file1.txt file1_hardlink.txt
ln -s file1.txt file1_symlink.txt
echo "Show inode numbers"
ls -li

# Part F - Quick I/O sanity checks
echo "Appending examples to pipelines_report.txt demonstrating overwrite vs append"
echo "" >> pipelines_report.txt
echo "# Part F: Quick I/O Sanity Checks" >> pipelines_report.txt
echo "# > vs >> Demo" >> pipelines_report.txt
echo "A > file.txt     # overwrites file.txt" >> pipelines_report.txt
echo "B >> file.txt    # appends to file.txt" >> pipelines_report.txt

echo "Appending examples to pipelines_report.txt demonstrating stderr only vs both"
echo "# 2> vs &> Example" >> pipelines_report.txt
echo "ls missing_file 2> errors.txt   # redirect stderr only" >> pipelines_report.txt
echo "ls missing_file &> all.txt      # redirect stdout and stderr" >> pipelines_report.txt
echo "2> captures only error messages, while &> captures both normal output and errors." >> pipelines_report.txt

echo "Appending examples to pipelines_report.txt demonstrating tee"
echo "# tee example" >> pipelines_report.txt
echo "'a b c' | tee saved.txt | wc -w" >> pipelines_report.txt
echo "tee writes output to a file while still passing it through the pipeline." >> pipelines_report.txt

