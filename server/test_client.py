import requests
import json

def test_server():
    url = "http://localhost:8000/check_quiz"
    
    # Test questions
    test_questions = [
        "4는 짝수인가?",
        "지구는 평평한가?",
        "물은 0도에서 끓는가?",
        "태평양은 대서양보다 넓은가?",
    ]
    
    headers = {
        'Content-Type': 'application/json',
    }
    
    for question in test_questions:
        print(f"\nTesting: {question}")
        data = {
            "question": question
        }
        
        try:
            response = requests.post(url, headers=headers, data=json.dumps(data))
            if response.status_code == 200:
                result = response.json()
                print(f"Answer: {result['answer']}")
            else:
                print(f"Error: {response.status_code} - {response.text}")
        except Exception as e:
            print(f"Exception: {str(e)}")

if __name__ == "__main__":
    test_server()