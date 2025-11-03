U1NW_FD: This dataset contains data collected from User 1 on Day 1, during which the participant performed walking trials using their normal walking style under consistent conditions.

U1NW_FD: This dataset contains data collected from the same user (User 1) on Day 2, again following their normal walking pattern to ensure comparability across sessions.

In total, each participant contributed approximately 12 minutes of walking data, collected over two separate days to capture potential variations in gait while maintaining overall consistency in walking behavior.


second, x acceleration, y acceleration, z acceleration, x data score, y data score, z data score

load the data
segmentation
no filter needed
extract meaningful features

select the optimal features
train the classifier

evaluate the performance


report
introduction - why is it important, introduce acceleration based authentication, objective of the report, mention a brief sum of all the topics
background - 10 -15 papers, should be uptodate articles(2022-2025), how did you select the paper (1 para, 5 lines)(keywords used, how did you filter(aim,what data they have used(segment size, total samples), how they preporcessing, what features they extracted, what algo they have used, how they train and tested the data, what is their accuracy)), table summary of the key findings. author, FA, Type of features(time,frequency domain), name of the classification, preformance, number of usrs, scenario(single date, multiple days, close days)

methodology - segment based, what is segment based, filter, before and after of filtering, what features are going to extract, why. etc

result and optimization - tables figures graphs and descriptions for that, optimization - feature selection, segment size, train/test ratio, number of neural nodes. combine the features of acc and gyro, fusion,

conclusion - future work, limitation etc
components of our system - data, preprocessing, feature extraction, reference and test vector, classiier, decision


