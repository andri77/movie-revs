
from fastapi import FastAPI, HTTPException
import uvicorn
import requests
from sumy.parsers.plaintext import PlaintextParser
from sumy.nlp.tokenizers import Tokenizer
from sumy.summarizers.lsa import LsaSummarizer
import nltk
import logging

# Configure logging
logging.basicConfig(filename='error.log', level=logging.ERROR, format='%(asctime)s - %(levelname)s - %(message)s')

# Download necessary NLTK data
nltk.download('punkt')
nltk.download('punkt_tab')

app = FastAPI()

TMDB_API_KEY = '693f85c796b3625fd74526720884c3f2'

@app.get("/summary/{movie_id}")
def get_summary(movie_id: int):
    try:
        reviews_text = ""
        try:
            response = requests.get(f"https://api.themoviedb.org/3/movie/{movie_id}/reviews?api_key={TMDB_API_KEY}")
            response.raise_for_status()
            reviews = response.json()['results']
            for review in reviews:
                reviews_text += review['content'] + " "
        except requests.exceptions.RequestException as e:
            logging.exception("Failed to fetch reviews:")
            raise HTTPException(status_code=500, detail=f"Failed to fetch reviews: {e}")

        if not reviews_text.strip():
            return {"summary": "No reviews available to summarize."}

        parser = PlaintextParser.from_string(reviews_text, Tokenizer("english"))
        summarizer = LsaSummarizer()
        summary = summarizer(parser.document, 2)  # Summarize to 2 sentences

        summary_text = " ".join([str(sentence) for sentence in summary])

        return {"summary": summary_text}
    except Exception as e:
        logging.exception("An unexpected error occurred:")
        raise HTTPException(status_code=500, detail=f"An unexpected error occurred: {e}")

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
