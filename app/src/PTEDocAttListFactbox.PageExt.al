pageextension 50700 "PTE Doc. Att. List Factbox" extends "Doc. Attachment List Factbox"
{
    layout
    {
        addlast(Group)
        {
            field("Document Reference ID"; Rec."Document Reference ID")
            {
                ApplicationArea = All;
                Visible = true;
            }
        }
    }
    actions
    {
        addlast(Processing)
        {
            action(TakePicture)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Take';
                Image = Camera;
                ToolTip = 'Activate the camera on the device.';
                Visible = CameraAvailable;

                trigger OnAction()
                begin
                    PTETakeNewPicture();
                end;
            }
            fileuploadaction(ImportPicture)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Import Pictures';
                Image = Picture;
                ToolTip = 'Import picture files.';

                trigger OnAction(files: List of [FileUpload])
                var
                    DocumentAttachment: Record "Document Attachment";
                    DocumentAttachmentMgmt: Codeunit "PTE Get RecRef Attach.";
                    RecRef: RecordRef;
                    Processed: Boolean;
                begin
                    Processed := DocumentAttachmentMgmt.GetRefTable(RecRef, Rec);
                    if Processed then begin
                        DocumentAttachment.SaveAttachment(files, RecRef);
                        RecRef.Close();
                    end;
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        CameraAvailable := Camera.IsAvailable();
    end;

    local procedure PTETakeNewPicture()
    var
        PictureInstream: InStream;
        PictureDescription: Text;
        EmptyGuid: Guid;
        DocumentAttachment: Record "Document Attachment";
        DocumentAttachmentMgmt: Codeunit "PTE Get RecRef Attach.";
        RecRef: RecordRef;
        Processed: Boolean;
    begin
        if Camera.GetPicture(PictureInstream, PictureDescription) then begin
            Processed := DocumentAttachmentMgmt.GetRefTable(RecRef, Rec);
            if Processed then begin
                Rec.init();
                Rec.ID := 0;
                Rec.SaveAttachmentFromStream(PictureInstream, RecRef, PictureDescription);
            end;
        end;
    end;

    var
        Camera: Codeunit Camera;
        CameraAvailable: Boolean;
        OverrideImageQst: Label 'The existing picture will be replaced. Do you want to continue?';
        DeleteImageQst: Label 'Are you sure you want to delete the picture?';
        SelectPictureTxt: Label 'Select a picture to upload';
        MimeTypeTok: Label 'image/jpeg', Locked = true;
        DeleteExportEnabled: Boolean;
}