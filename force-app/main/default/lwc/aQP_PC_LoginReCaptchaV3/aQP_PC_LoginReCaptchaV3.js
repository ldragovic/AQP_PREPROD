/**
 * Created by fabriziocitro on 08/07/25.
 */

import { LightningElement, api } from "lwc";
import { withBasePath, withVfPagePath } from "c/aQP_urlUtils";
import verifyRecaptcha from "@salesforce/apex/AQP_PC_ReCaptchaController.verifyRecaptcha";
import loginUser from "@salesforce/apex/AQP_PC_ReCaptchaController.loginUser";
import ACCEDI_LABEL from "@salesforce/label/c.AQP_PC_LF_Accedi_Button_Label";
import LABEL_RECAPTCHA_IN_PROGRESS from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Recaptcha_InProgress";
import LABEL_RECAPTCHA_FAILED from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Recaptcha_Failed";
import LABEL_RECAPTCHA_ERROR from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Recaptcha_Error";
import LABEL_LOGIN_ERROR from "@salesforce/label/c.AQP_PC_LoginReCaptchaV3_Error_Login";
import LABEL_ERROR_PREFIX from "@salesforce/label/c.AQP_PC_LoginReCaptchaV3_Error_Prefix";

export default class AQP_PC_LoginReCaptchaV3 extends LightningElement {
    @api username;
    @api password;
    startURL;
    loginUsername;
    loginPassword;

    message;
    token;
    vfPageUrl = withVfPagePath("AQP_PC_LoginReCaptchaV3_VP");
    labels = {
        loginButton: ACCEDI_LABEL,
        recaptchaInProgress: LABEL_RECAPTCHA_IN_PROGRESS,
        recaptchaFailed: LABEL_RECAPTCHA_FAILED,
        recaptchaError: LABEL_RECAPTCHA_ERROR,
        loginError: LABEL_LOGIN_ERROR,
        errorPrefix: LABEL_ERROR_PREFIX
    };
    accediLabel = this.labels.loginButton;

    get isInformativeMessage() {
        return this.message === this.labels.recaptchaInProgress;
    }

    get messageRole() {
        return this.isInformativeMessage ? "status" : "alert";
    }

    get messageAriaLive() {
        return this.isInformativeMessage ? "polite" : "assertive";
    }

    connectedCallback() {
        this.startURL = withBasePath("/");
        console.log(this.startURL);
        window.addEventListener("message", (event) => {
            if (event.data && event.data.action === "handleMessage") {
                this.handleMessage(event);
            }
        });
    }

    handleMessage(event) {
        if (event.data && event.data.recaptchaToken) {
            this.token = event.data.recaptchaToken;
            this.verifyToken();
        }
    }

    handleLogin() {
        this.message = this.labels.recaptchaInProgress;
        const iframe = this.template.querySelector("iframe");
        if (iframe && iframe.contentWindow) {
            iframe.contentWindow.postMessage({ action: "executeCaptcha" }, "*");
        }
    }

    requestLoginFromParent() {
        this.dispatchEvent(new CustomEvent("loginrequest", { bubbles: true, composed: true }));
    }

    @api
    triggerLogin(credentials = {}) {
        this.loginUsername = credentials.username || this.username || "";
        this.loginPassword = credentials.password || this.password || "";
        this.handleLogin();
    }

    verifyToken() {
        verifyRecaptcha({ token: this.token })
            .then((result) => {
                const score = result.score;
                if (score >= 0.5) {
                    this.callLogin();
                } else {
                    this.message = this.labels.recaptchaFailed;
                }
            })
            .catch(() => {
                this.message = this.labels.recaptchaError;
            });
    }

    callLogin() {
        loginUser({
            username: this.loginUsername || this.username || "",
            password: this.loginPassword || this.password || "",
            startUrl: this.startURL
        })
            .then((result) => {
                if (result.success && result.redirectUrl) {
                    window.location = result.redirectUrl;
                } else if (!result.success && result.error) {
                    this.message = this.labels.errorPrefix.replace("{0}", result.error);
                }
            })
            .catch(() => {
                this.message = this.labels.loginError;
            });
    }

    handleIframeLoaded() {
        console.log("Iframe caricato");
    }
}