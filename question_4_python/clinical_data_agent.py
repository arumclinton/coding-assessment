
import json

# create_prompt() function
# --------------------------------------------------------------
# LLM Prompt Construction
# --------------------------------------------------------------
def create_prompt(question, schema):

    prompt = f"""
    You are a clinical trial data assistant.

    Your task is to interpret natural-language questions
    about adverse events in a clinical trial dataset.

    Dataset schema:
    {json.dumps(schema, indent=2)}

    User question:
    {question}

    Instructions:
    1. Identify the dataset variable relevant to the question.
    2. Extract the filtering value from the question.
    3. Use the dataset schema to determine the correct variable.
    4. Match the filtering value to an available dataset value.
    5. Return ONLY a valid JSON object containing:
       - target_column
       - filter_value

    Example output:
    {{
        "target_column": "AESEV",
        "filter_value": "MODERATE"
    }}

    Do not include explanations or additional text.
    """

    return prompt

# --------------------------------------------------------------
# Mock_LLM() function
# --------------------------------------------------------------

# Predefined responses for three assessment test cases
mock_responses = {
    "moderate_severity": {
        "target_column": "AESEV",
        "filter_value": "MODERATE"
    },

    "nausea": {
        "target_column": "AETERM",
        "filter_value": "NAUSEA"
    },

    "cardiac_disorders": {
        "target_column": "AESOC",
        "filter_value": "CARDIAC DISORDERS"
    }
}



# Associate each Question with a response - Assessment demonstration questions

test_questions = {
    "Give me subjects who experienced moderate adverse events.":
        mock_responses["moderate_severity"],

    "Which subjects experienced nausea?":
        mock_responses["nausea"],

    "Find subjects with cardiac disorders.":
        mock_responses["cardiac_disorders"]
}


def mock_llm(prompt):

    for question, response in test_questions.items():

        if question in prompt:
            return json.dumps(response)

    raise ValueError(
        "Mock LLM: No predefined response for this question."
    )


# --------------------------------------------------------------
# ClinicalTrialDataAgent class
# --------------------------------------------------------------
class ClinicalTrialDataAgent:

    def __init__(self, dataframe, schema, llm):
        self.df = dataframe
        self.schema = schema
        self.llm = llm

    def ask(self, question):

        # Step 1: Construct the prompt
        prompt = create_prompt(question, self.schema)

        # Step 2: Obtain the LLM response
        response = self.llm(prompt)

        # Step 3: Parse the JSON response
        if isinstance(response, str):
            response = json.loads(response)

        # Step 4: Validate the response
        column = response["target_column"]
        value = response["filter_value"]

        if column not in self.schema or column not in self.df.columns:
            raise ValueError(f"Invalid target column: {column}")

        if column not in ["AESEV", "AETERM", "AESOC"]:
            raise ValueError("Column is not available for filtering")

        valid_values = self.schema[column]["values"]

        if value not in valid_values:
            raise ValueError(f"Invalid filter value: {value}")

        # Step 5: Apply the Pandas filter
        filtered_ae = self.df[self.df[column] == value]

        # Step 6: Extract unique subjects
        subject_ids = sorted(
            filtered_ae["USUBJID"].dropna().unique().tolist()
        )

        return {
            "question": question,
            "target_column": column,
            "filter_value": value,
            "unique_subject_count": len(subject_ids),
            "subject_ids": subject_ids
        }
