@RestResource(urlMapping='/deleteFileAsAdmin')
global class AQP_DeleteFileAsAdmin {
    @HttpPost
    global static string doPost(String fileId) {
        try {
            ContentDocument cd = new ContentDocument();
            cd.Id = fileId;
            delete cd;
        } catch (Exception e) {
            return 'KO';
        }
        return 'OK';
    }
}