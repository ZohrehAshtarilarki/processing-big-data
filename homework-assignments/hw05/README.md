# HW05 - sed Text Cleaning Pipeline

In this homework, I built a reproducible shell pipeline to extract, clean, tokenize, and count Amazon review text using `sed` and standard Unix tools.  
First, I selected one `product_id` that had multiple reviews with noisy text features such as HTML tags or punctuation, and I saved that value in `product_id.txt`.  
Next, I extracted the `review_body` field for that product into `review_body_raw.txt`, which gave me one review per line for downstream processing.  
Then I cleaned the text in `review_body_clean.txt` by removing HTML tags, punctuation, and common stopwords, and by normalizing whitespace so the text became easier to analyze.  
After cleaning, I tokenized the text into one token per line and counted frequencies to create `tokens_top.tsv`, sorted from most frequent to least frequent.  
This step matters because token counts help reveal dominant themes, common product issues, and repeated language patterns across reviews.  
One insight from the token counts was that the most frequent words showed the main topics customers discussed about the product.  
Another insight was that cleaning removed noisy text artifacts, which made the important words stand out much more clearly in the final frequency table.  
Finally, I used `tokens_top.tsv` to create `wordcloud.png`, which provides a quick visual summary of the most common review themes.

