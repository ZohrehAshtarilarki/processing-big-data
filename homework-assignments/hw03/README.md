In this assignment, I used standard Unix commands to analyze a 10,000-review sample of Amazon mystery-related reviews. I used grep to filter reviews by keywords and shuf to randomly sample 10,000 rows while preserving the header. To compute frequency tables, I used tail to remove the header, cut to extract specific columns, sort and uniq -c to count occurrences, and sort -nr to rank results by frequency.

The star-rating distribution shows that 5-star reviews (4,930) and 4-star reviews (2,586) dominate the dataset, indicating that mystery-related products generally receive positive feedback. Lower ratings (1-star and 2-star) are relatively rare compared to higher ratings. 

Among customers, most users contributed only a small number of reviews, with the top reviewer authoring 14 reviews, suggesting that review activity is distributed across many customers rather than dominated by a few individuals. 

For products, "The Secret Society® - Hidden Mystery" had by far the highest number of reviews (702), significantly more than any other product. In terms of categories, Digital_Ebook_Purchase was the most frequent category (2,635), followed by Video DVD and Books, indicating that digital and entertainment media dominate mystery-related reviews in this sample.





