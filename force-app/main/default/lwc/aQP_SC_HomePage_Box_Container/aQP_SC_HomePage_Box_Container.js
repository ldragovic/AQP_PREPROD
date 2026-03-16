import { LightningElement } from "lwc";
import animatedImagesResource from "@salesforce/resourceUrl/boxSCAQP";
import staticImagesResource from "@salesforce/resourceUrl/staticBoxSCAQP";

export default class AQP_SC_HomePage_Box_Container extends LightningElement {
    // Array delle box
    boxes = [
        {
            id: "1",
            label: "APRI UN CASE",
            animatedImagePath: "tickets.gif",
            staticImagePath: "tickets-0000.jpg",
            linkUrl: "/s/crea-case"
        }/*,
        {
            id: "2",
            label: "DOMANDE FREQUENTI",
            animatedImagePath: "faq.gif",
            staticImagePath: "faq.png",
            linkUrl: "/s/some/link5"
        },
        {
            id: "3",
            label: "MANUALI",
            animatedImagePath: "manual.gif",
            staticImagePath: "manual.png",
            linkUrl: "/s/some/link3"
        }
        ,
        {
            id: '4',
            label: 'CONTATTA AQP',
            animatedImagePath: 'chat.gif',
            staticImagePath: 'chat.png',
            linkUrl: '/some/link4'
        }*/
    ];

    get boxesWithImageUrl() {
        return this.boxes.map((box) => ({
            ...box,
            staticImageUrl: `${staticImagesResource}/${box.staticImagePath}`,
            animatedImageUrl: `${animatedImagesResource}/${box.animatedImagePath}`
        }));
    }
    handleMouseEnter(event) {
        const linkEl = event.currentTarget;
        const imgEl = linkEl.querySelector("img");
        const animatedSrc = imgEl.dataset.animatedSrc;
        if (animatedSrc) {
            imgEl.src = animatedSrc;
        }
        linkEl.classList.add("hovered");
    }

    handleMouseLeave(event) {
        const linkEl = event.currentTarget;
        const imgEl = linkEl.querySelector("img");
        const staticSrc = imgEl.dataset.staticSrc;
        if (staticSrc) {
            imgEl.src = staticSrc;
        }
        linkEl.classList.remove("hovered");
    }
}