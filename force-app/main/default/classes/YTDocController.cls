public with sharing class YTDocController {
    @AuraEnabled
    public static Id createWatchedVideo(Id docId, String videoId, Id userId) {
        List<Watched_Video__c> existing = [
            SELECT Id
            FROM Watched_Video__c
            WHERE Training_Documentation__c = :docId
              AND Video_ID__c = :videoId
              AND User__c = :userId
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        if (!existing.isEmpty()) {
            return existing[0].Id;
        }

        Training_Documentation__c doc = [
            SELECT Id, Title__c
            FROM Training_Documentation__c
            WHERE Id = :docId
            LIMIT 1
        ];

        Watched_Video__c record = new Watched_Video__c();
        record.Training_Documentation__c = docId;
        record.Video_ID__c = videoId;
        record.User__c = userId;
        record.Start_Time__c = System.now();
        record.Title__c = doc.Title__c;
        insert record;
        return record.Id;
    }

    @AuraEnabled
    public static void completeWatchedVideo(Id recordId) {
        Watched_Video__c rec = [
            SELECT Id, Completed_Video__c, End_Time__c
            FROM Watched_Video__c
            WHERE Id = :recordId
            LIMIT 1
        ];
        rec.Completed_Video__c = true;
        rec.End_Time__c = System.now();
        update rec;
    }
}
