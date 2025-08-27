@IsTest
public class YTDocControllerTest {
    @TestSetup
    static void setup() {
        Training_Documentation__c doc = new Training_Documentation__c(
            YouTubeID__c = 'test123',
            Title__c = 'Test Doc Title'
        );
        insert doc;
    }

    @IsTest
    static void testCreateAndCompleteVideoForDoc() {
        Training_Documentation__c doc = [SELECT Id, Title__c FROM Training_Documentation__c LIMIT 1];
        Id userId = UserInfo.getUserId();
        String vid = 'video123';

        Test.startTest();

        // Create watched video
        Id recordId = YTDocController.createWatchedVideo(doc.Id, vid, userId);

        // Complete it
        YTDocController.completeWatchedVideo(recordId);

        Test.stopTest();

        // Validate record
        Watched_Video__c rec = [
            SELECT Training_Documentation__c, Video_ID__c, User__c,
                   Start_Time__c, Completed_Video__c, End_Time__c, Title__c
            FROM Watched_Video__c
            WHERE Id = :recordId
        ];

        System.assertEquals(doc.Id, rec.Training_Documentation__c, 'Doc lookup should be set');
        System.assertEquals(vid, rec.Video_ID__c, 'Video ID should match');
        System.assertEquals(userId, rec.User__c, 'User should match');
        System.assertNotEquals(null, rec.Start_Time__c, 'Start time must be set');
        System.assertEquals(true, rec.Completed_Video__c, 'Should be marked completed');
        System.assertNotEquals(null, rec.End_Time__c, 'End time should be set');
        System.assertEquals(doc.Title__c, rec.Title__c, 'Title should be copied from documentation');
    }
}
