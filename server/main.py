from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import google.generativeai as genai
import os
from dotenv import load_dotenv
import logging

# Load environment variables
load_dotenv()

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Configure the Google Generative AI with the API key
api_key = os.getenv("GEMINI_API_KEY")
if not api_key:
    raise ValueError("GEMINI_API_KEY not found in environment variables")
    
genai.configure(api_key=api_key)

# Set up the model
model = genai.GenerativeModel('gemini-2.5-flash')

# Create FastAPI app
app = FastAPI(
    title="Quiz Answerer API",
    description="An API that determines if a quiz question is true (O) or false (X)",
    version="1.0.0"
)

# Define request body model
class QuizRequest(BaseModel):
    question: str

# Define response model
class QuizResponse(BaseModel):
    answer: str

@app.get("/")
async def root():
    return {"message": "Quiz Answerer API is running!"}

@app.post("/check_quiz", response_model=QuizResponse)
async def check_quiz(request: QuizRequest):
    try:
        logger.info(f"Received question: {request.question}")
        
        # Create a prompt that strictly asks for O or X answer
        prompt = f"""
        질문: {request.question}
        
        지시사항:
        - 이 질문이 사실인지 아닌지를 판단해주세요.
        - 반드시 'O' 또는 'X' 둘 중 하나만 응답해주세요.
        - 다른 설명이나 추가 정보는 절대 포함하지 마세요.
        - 응답은 반드시 대문자 O 또는 X여야 합니다.
        - 예: "지구는 둥글다" → O, "물고기는 하늘을 날 수 있다" → X
        """
        
        # Generate content using the model
        response = model.generate_content(prompt)
        
        # Extract the text response
        answer_text = response.text.strip()
        logger.info(f"Model response: {answer_text}")
        
        # Validate and normalize the response
        if 'o' in answer_text.lower():
            final_answer = 'O'
        elif 'x' in answer_text.lower() or 'f' in answer_text.lower():  # 'F' might be used for false
            final_answer = 'X'
        else:
            # If the response doesn't clearly contain O or X, try to parse it
            # Sometimes the model might respond with "True" or "False"
            if any(word in answer_text.lower() for word in ['true', 'correct', 'yes']):
                final_answer = 'O'
            elif any(word in answer_text.lower() for word in ['false', 'incorrect', 'no']):
                final_answer = 'X'
            else:
                # Default to O if uncertain
                final_answer = 'O'
                logger.warning(f"Uncertain response, defaulting to O: {answer_text}")
        
        logger.info(f"Final answer: {final_answer}")
        
        return QuizResponse(answer=final_answer)
    
    except Exception as e:
        logger.error(f"Error processing question: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Error processing question: {str(e)}")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)