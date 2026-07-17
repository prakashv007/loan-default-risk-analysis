import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report,confusion_matrix

data = pd.read_csv(r"D:\project\Loan Default Risk & Portfolio Segmentation Analysis\data\cleaned_loan_data.csv", low_memory=False)
df = data[(data["annual_inc"] >= 1000) & (data["dti"] != 999)]
df = df.drop(columns=["sub_grade", "loan_status"])
df = pd.get_dummies(df, columns=["term", "grade", "emp_length", "home_ownership", "verification_status", "purpose", "addr_state"])
X = df.drop(columns=["default"])
y = df["default"]

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)
print(X_train.shape, X_test.shape, y_train.shape, y_test.shape)

scaler =StandardScaler()
numeric_cols = ['loan_amnt', 'int_rate', 'installment', 'annual_inc', 'dti', 
                'delinq_2yrs', 'open_acc', 'pub_rec', 'revol_util', 'total_acc']
X_train[numeric_cols] = scaler.fit_transform(X_train[numeric_cols])
X_test[numeric_cols] = scaler.transform(X_test[numeric_cols])


model = LogisticRegression(max_iter=1000,class_weight = "balanced")
model.fit(X_train,y_train)

y_pred = model.predict_proba(X_test)[:,1]
y_pred_new=(y_pred>=0.4).astype(int)

print(classification_report(y_test,y_pred_new))
print(confusion_matrix(y_test,y_pred_new))

imporatance = pd.DataFrame({
    "feature":X.columns,
    "coefficient":model.coef_[0]
}).sort_values(by="coefficient",ascending=False)

print(imporatance.head(10))
print(imporatance.tail(10))




print("executed")