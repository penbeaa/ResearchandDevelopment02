using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using EventModel;
using EventModel.Models;



namespace EventModel.Controllers
{
    
    public class HomeController : Controller
    {
        EventDBEntities1 db = new EventDBEntities1();

      
        [HttpGet]
        public ActionResult EventData()
        {
            var events = db.Events.ToList();
            return View(events);
        }

        
        [HttpGet]
        public ActionResult Create()
        {
            return PartialView("_Create");
        }

      
        [HttpPost]
        public ActionResult Create(Event evt)
        {
            if (ModelState.IsValid)
            {
                db.Events.Add(evt);
                db.SaveChanges();
                return RedirectToAction("EventData");
            }
            return View(evt);
        }

        [HttpGet]
        public ActionResult EditUpdate(int id)
        {
            var evt = db.Events.SingleOrDefault(x => x.Id == id);

            if (evt == null)
                return HttpNotFound();

            return View(evt);
        }

   
        [HttpPost]
        public ActionResult EditUpdate(Event evt)
        {
            if (ModelState.IsValid)
            {
                var existing = db.Events.SingleOrDefault(x => x.Id == evt.Id);

                if (existing == null)
                    return HttpNotFound();

                
                existing.EventName = evt.EventName;
                existing.Organizer = evt.Organizer;
                existing.Venue = evt.Venue;
                existing.EventDate = evt.EventDate;
                existing.EventType = evt.EventType;

                db.SaveChanges();
                return RedirectToAction("EventData");
            }

            return View(evt);
        }

        [HttpPost]
        public ActionResult Delete(int id)
        {
            var evt = db.Events.SingleOrDefault(x => x.Id == id);

            if (evt == null)
                return HttpNotFound();

            db.Events.Remove(evt);
            db.SaveChanges();

            return RedirectToAction("EventData");
        }


    }
}