# The record from P and M which is converted from teh XML feed, the case has been presvered for ease of conversion, this is for each assignment
# All the fields are converted into strings 
#
# + PERSON_NUMBER - Employee Numner  
# + LAST_NAME - Last name  
# + FIRST_NAME - First Name  
# + TITLE - Title
# + WORK_EMAIL_ADDRESS - Work Email  
# + EOPAS_EMP_STATUS - Employee Status for Eopas  
# + PPOS_ACT_TERM_DATE - Date
# + NI_NUMBER - National Insurance Number  
# + DATE_OF_BIRTH - Date of Birth
# + ASG_NUMBER - assingment number emp-asgNo
# + JOB_FUNCTION_DESC - HR Jub Function
# + JOB_TITLE - HR title
# + ASG_START_DATE - Start date of the assignment  
# + ASG_END_DATE - Assignment end date
# + WORK_PHONE_NO - Workplace phone numnber 
# + L1_DEPT_NAME - Level 1 Org Code
# + L3_DEPT_NAME - Level 3 org code  
# + DEPT_NAME - Level 3 Description
# + L4_DEPT_NAME - Level 4 Description  
# + PROCESS_TO_EOPAS - field description
public type HRperson record {
    readonly string PERSON_NUMBER;
    string LAST_NAME = "";
    string FIRST_NAME = "";
    string TITLE = "";
    string WORK_EMAIL_ADDRESS = "";
    string EOPAS_EMP_STATUS = "";
    string PPOS_ACT_TERM_DATE = ""; // Default this value just in case

    string NI_NUMBER = "";
    string DATE_OF_BIRTH = "";


    readonly string ASG_NUMBER;
    string JOB_FUNCTION_DESC = "";
    string JOB_TITLE = "";
    string ASG_START_DATE = "";
    string ASG_END_DATE = "";
    string WORK_PHONE_NO = "";
    string L1_DEPT_NAME = "";
    string L3_DEPT_NAME = "";
    string DEPT_NAME = "";
    string L4_DEPT_NAME = "";
    string PROCESS_TO_EOPAS = "";
};


type PersonForJson record {
    string PersonnelReference;
    string FamilyName;
    string GivenName;
    string? Title;
    string? PersonalEmailAddress;
    string? EmploymentStatus;
    string? DateOfBirth;
    string? NationalInsuranceNumber;
    string? EmploymentTerminationDate;
    boolean? PortalShowHelpOnStartUp;
    boolean? SuspendPortalAccess;
};