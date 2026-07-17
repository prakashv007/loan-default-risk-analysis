import pandas as pd 

df = pd.read_csv(r"D:\project\Loan Default Risk & Portfolio Segmentation Analysis\data\loan.csv", low_memory=False)

columns_to_keep = [
    'loan_amnt', 'term', 'int_rate', 'installment', 'grade', 'sub_grade',
    'emp_length', 'home_ownership', 'annual_inc', 'verification_status',
    'purpose', 'dti', 'delinq_2yrs', 'open_acc', 'pub_rec', 'revol_util',
    'total_acc', 'addr_state', 'loan_status'
]

newdf = df[columns_to_keep]



newdf["emp_length"] = newdf["emp_length"].fillna("Unknown")
newdf = newdf.dropna(subset=['annual_inc', 'dti', 'delinq_2yrs', 'open_acc', 'pub_rec', 'revol_util', 'total_acc'])


newdf = newdf[newdf['loan_status'].isin(['Fully Paid', 'Charged Off'])]
newdf['default'] = (newdf['loan_status'] == 'Charged Off').astype(int)

print(newdf.shape)
print(newdf['default'].value_counts())
newdf.to_csv(r"D:\project\Loan Default Risk & Portfolio Segmentation Analysis\data\cleaned_loan_data.csv", index=False)
print("Saved successfully")