import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';
import createWatchedVideo from '@salesforce/apex/YTDocController.createWatchedVideo';
import completeWatchedVideo from '@salesforce/apex/YTDocController.completeWatchedVideo';
import YOUTUBE_FIELD from '@salesforce/schema/Training_Documentation__c.YouTubeID__c';

export default class YouTubeTrainingAndDocumentation extends LightningElement {
  @api recordId;
  youTubeId;
  vfUrl;
  watchedVideoId;
  boundHandleMessage;

  @wire(getRecord, { recordId: '$recordId', fields: [YOUTUBE_FIELD] })
  wiredDoc({ error, data }) {
    if (data) {
      this.youTubeId = data.fields.YouTubeID__c.value;
      if (this.youTubeId) {
        this.vfUrl = `/apex/YouTubePlayerVF?vid=${encodeURIComponent(this.youTubeId)}`;
      }
    } else if (error) {
      console.error('Error loading Training_Documentation__c:', error);
    }
  }

  connectedCallback() {
    this.boundHandleMessage = this.handleMessage.bind(this);
    window.addEventListener('message', this.boundHandleMessage);
  }
  disconnectedCallback() {
    if (this.boundHandleMessage) {
      window.removeEventListener('message', this.boundHandleMessage);
    }
  }

  async handleMessage(event) {
    try {
      if (typeof event.data !== 'string') return;
      const msg = JSON.parse(event.data);
      if (!msg || !msg.videoId) return;

      if (msg.event === 'videoPlaying') {
        if (!this.watchedVideoId) {
          this.watchedVideoId = await createWatchedVideo({
            docId: this.recordId,
            videoId: msg.videoId,
            userId: USER_ID
          });
        }
      }
      if (msg.event === 'videoEnd' && this.watchedVideoId) {
        await completeWatchedVideo({ recordId: this.watchedVideoId });
      }
    } catch (e) {
      console.error(e);
    }
  }
}
