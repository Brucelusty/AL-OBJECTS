namespace Masterways.Masterways;

page 50535 "SMS Modify"
{
    ApplicationArea = All;
    Caption = 'SMS Modify';
    PageType = List;
    SourceTable = "Sky SMS Messages";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Account To Charge"; Rec."Account To Charge")
                {
                    ToolTip = 'Specifies the value of the Account To Charge field.', Comment = '%';
                }
                field("Charge Member"; Rec."Charge Member")
                {
                    ToolTip = 'Specifies the value of the Charge Member field.', Comment = '%';
                }
                field(Finalized; Rec.Finalized)
                {
                    ToolTip = 'Specifies the value of the Finalized field.', Comment = '%';
                }
                field("Insufficient Balance"; Rec."Insufficient Balance")
                {
                    ToolTip = 'Specifies the value of the Insufficient Balance field.', Comment = '%';
                }
                field("Message ID"; Rec."Message ID")
                {
                    ToolTip = 'Specifies the value of the Message ID field.', Comment = '%';
                }
                field("Partner ID"; Rec."Partner ID")
                {
                    ToolTip = 'Specifies the value of the Partner ID field.', Comment = '%';
                }
                field(Posted; Rec.Posted)
                {
                    ToolTip = 'Specifies the value of the Posted field.', Comment = '%';
                }
                field(Response; Rec.Response)
                {
                    ToolTip = 'Specifies the value of the Response field.', Comment = '%';
                }
                field("SMS Date"; Rec."SMS Date")
                {
                    ToolTip = 'Specifies the value of the SMS Date field.', Comment = '%';
                }
                field(Shortcode; Rec.Shortcode)
                {
                    ToolTip = 'Specifies the value of the Shortcode field.', Comment = '%';
                }
                field(Status; Rec.Status)
                {
                    ToolTip = 'Specifies the value of the Status field.', Comment = '%';
                }
                field(SystemCreatedAt; Rec.SystemCreatedAt)
                {
                    ToolTip = 'Specifies the value of the SystemCreatedAt field.', Comment = '%';
                }
                field(SystemCreatedBy; Rec.SystemCreatedBy)
                {
                    ToolTip = 'Specifies the value of the SystemCreatedBy field.', Comment = '%';
                }
                field(SystemId; Rec.SystemId)
                {
                    ToolTip = 'Specifies the value of the SystemId field.', Comment = '%';
                }
                field(SystemModifiedAt; Rec.SystemModifiedAt)
                {
                    ToolTip = 'Specifies the value of the SystemModifiedAt field.', Comment = '%';
                }
                field(SystemModifiedBy; Rec.SystemModifiedBy)
                {
                    ToolTip = 'Specifies the value of the SystemModifiedBy field.', Comment = '%';
                }
                field(date_created; Rec.date_created)
                {
                    ToolTip = 'Specifies the value of the date_created field.', Comment = '%';
                }
                field(date_scheduled; Rec.date_scheduled)
                {
                    ToolTip = 'Specifies the value of the date_scheduled field.', Comment = '%';
                }
                field(msg; Rec.msg)
                {
                    ToolTip = 'Specifies the value of the msg field.', Comment = '%';
                }
                field(msg_category; Rec.msg_category)
                {
                    ToolTip = 'Specifies the value of the msg_category field.', Comment = '%';
                }
                field(msg_charge; Rec.msg_charge)
                {
                    ToolTip = 'Specifies the value of the msg_charge field.', Comment = '%';
                }
                field(msg_charge_applied; Rec.msg_charge_applied)
                {
                    ToolTip = 'Specifies the value of the msg_charge_applied field.', Comment = '%';
                }
                field(msg_command; Rec.msg_command)
                {
                    ToolTip = 'Specifies the value of the msg_command field.', Comment = '%';
                }
                field(msg_destination_reference; Rec.msg_destination_reference)
                {
                    ToolTip = 'Specifies the value of the msg_destination_reference field.', Comment = '%';
                }
                field(msg_format; Rec.msg_format)
                {
                    ToolTip = 'Specifies the value of the msg_format field.', Comment = '%';
                }
                field(msg_general_flag; Rec.msg_general_flag)
                {
                    ToolTip = 'Specifies the value of the msg_general_flag field.', Comment = '%';
                }
                field(msg_id; Rec.msg_id)
                {
                    ToolTip = 'Specifies the value of the msg_id field.', Comment = '%';
                }
                field(msg_mode; Rec.msg_mode)
                {
                    ToolTip = 'Specifies the value of the msg_mode field.', Comment = '%';
                }
                field(msg_priority; Rec.msg_priority)
                {
                    ToolTip = 'Specifies the value of the msg_priority field.', Comment = '%';
                }
                field(msg_product_id; Rec.msg_product_id)
                {
                    ToolTip = 'Specifies the value of the msg_product_id field.', Comment = '%';
                }
                field(msg_provider_code; Rec.msg_provider_code)
                {
                    ToolTip = 'Specifies the value of the msg_provider_code field.', Comment = '%';
                }
                field(msg_request_application; Rec.msg_request_application)
                {
                    ToolTip = 'Specifies the value of the msg_request_application field.', Comment = '%';
                }
                field(msg_request_correlation_id; Rec.msg_request_correlation_id)
                {
                    ToolTip = 'Specifies the value of the msg_request_correlation_id field.', Comment = '%';
                }
                field(msg_response; Rec.msg_response)
                {
                    ToolTip = 'Specifies the value of the msg_response field.', Comment = '%';
                }
                field(msg_response_code; Rec.msg_response_code)
                {
                    ToolTip = 'Specifies the value of the msg_response_code field.', Comment = '%';
                }
                field(msg_response_date; Rec.msg_response_date)
                {
                    ToolTip = 'Specifies the value of the msg_response_date field.', Comment = '%';
                }
                field(msg_response_description; Rec.msg_response_description)
                {
                    ToolTip = 'Specifies the value of the msg_response_description field.', Comment = '%';
                }
                field(msg_response_integrity_hash; Rec.msg_response_integrity_hash)
                {
                    ToolTip = 'Specifies the value of the msg_response_integrity_hash field.', Comment = '%';
                }
                field(msg_response_xml_data; Rec.msg_response_xml_data)
                {
                    ToolTip = 'Specifies the value of the msg_response_xml_data field.', Comment = '%';
                }
                field(msg_result; Rec.msg_result)
                {
                    ToolTip = 'Specifies the value of the msg_result field.', Comment = '%';
                }
                field(msg_result_code; Rec.msg_result_code)
                {
                    ToolTip = 'Specifies the value of the msg_result_code field.', Comment = '%';
                }
                field(msg_result_date; Rec.msg_result_date)
                {
                    ToolTip = 'Specifies the value of the msg_result_date field.', Comment = '%';
                }
                field(msg_result_description; Rec.msg_result_description)
                {
                    ToolTip = 'Specifies the value of the msg_result_description field.', Comment = '%';
                }
                field(msg_result_integrity_hash; Rec.msg_result_integrity_hash)
                {
                    ToolTip = 'Specifies the value of the msg_result_integrity_hash field.', Comment = '%';
                }
                field(msg_result_submit_count; Rec.msg_result_submit_count)
                {
                    ToolTip = 'Specifies the value of the msg_result_submit_count field.', Comment = '%';
                }
                field(msg_result_submit_date; Rec.msg_result_submit_date)
                {
                    ToolTip = 'Specifies the value of the msg_result_submit_date field.', Comment = '%';
                }
                field(msg_result_submit_description; Rec.msg_result_submit_description)
                {
                    ToolTip = 'Specifies the value of the msg_result_submit_description field.', Comment = '%';
                }
                field(msg_result_submit_status; Rec.msg_result_submit_status)
                {
                    ToolTip = 'Specifies the value of the msg_result_submit_status field.', Comment = '%';
                }
                field(msg_result_xml_data; Rec.msg_result_xml_data)
                {
                    ToolTip = 'Specifies the value of the msg_result_xml_data field.', Comment = '%';
                }
                field(msg_send_count; Rec.msg_send_count)
                {
                    ToolTip = 'Specifies the value of the msg_send_count field.', Comment = '%';
                }
                field(msg_send_integrity_hash; Rec.msg_send_integrity_hash)
                {
                    ToolTip = 'Specifies the value of the msg_send_integrity_hash field.', Comment = '%';
                }
                field(msg_sensitivity; Rec.msg_sensitivity)
                {
                    ToolTip = 'Specifies the value of the msg_sensitivity field.', Comment = '%';
                }
                field(msg_source_application; Rec.msg_source_application)
                {
                    ToolTip = 'Specifies the value of the msg_source_application field.', Comment = '%';
                }
                field(msg_source_reference; Rec.msg_source_reference)
                {
                    ToolTip = 'Specifies the value of the msg_source_reference field.', Comment = '%';
                }
                field(msg_status_code; Rec.msg_status_code)
                {
                    ToolTip = 'Specifies the value of the msg_status_code field.', Comment = '%';
                }
                field(msg_status_date; Rec.msg_status_date)
                {
                    ToolTip = 'Specifies the value of the msg_status_date field.', Comment = '%';
                }
                field(msg_status_description; Rec.msg_status_description)
                {
                    ToolTip = 'Specifies the value of the msg_status_description field.', Comment = '%';
                }
                field(msg_type; Rec.msg_type)
                {
                    ToolTip = 'Specifies the value of the msg_type field.', Comment = '%';
                }
                field(msg_xml_data; Rec.msg_xml_data)
                {
                    ToolTip = 'Specifies the value of the msg_xml_data field.', Comment = '%';
                }
                field(originator_id; Rec.originator_id)
                {
                    ToolTip = 'Specifies the value of the originator_id field.', Comment = '%';
                }
                field(receiver; Rec.receiver)
                {
                    ToolTip = 'Specifies the value of the receiver field.', Comment = '%';
                }
                field(receiver_type; Rec.receiver_type)
                {
                    ToolTip = 'Specifies the value of the receiver_type field.', Comment = '%';
                }
                field(schedule_msg; Rec.schedule_msg)
                {
                    ToolTip = 'Specifies the value of the schedule_msg field.', Comment = '%';
                }
                field(sender; Rec.sender)
                {
                    ToolTip = 'Specifies the value of the sender field.', Comment = '%';
                }
                field(sender_type; Rec.sender_type)
                {
                    ToolTip = 'Specifies the value of the sender_type field.', Comment = '%';
                }
                field(server_id; Rec.server_id)
                {
                    ToolTip = 'Specifies the value of the server_id field.', Comment = '%';
                }
                field(transaction_date; Rec.transaction_date)
                {
                    ToolTip = 'Specifies the value of the transaction_date field.', Comment = '%';
                }
                field(transaction_id; Rec.transaction_id)
                {
                    ToolTip = 'Specifies the value of the transaction_id field.', Comment = '%';
                }
            }
        }
    }
}
